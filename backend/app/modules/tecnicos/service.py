from datetime import datetime

from fastapi import HTTPException, status
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, joinedload

from app.core.security import hash_password
from app.modules.especialidades.model import Especialidad
from app.modules.tecnicos.model import Tecnico
from app.modules.talleres.model import Taller
from app.modules.usuarios.model import Usuario, UsuarioRol, Rol
from app.utils.bitacora import registrar_bitacora


def _get_taller_by_user(db: Session, usuario_actual: Usuario) -> Taller:
    taller = db.query(Taller).filter(Taller.usuario_id == usuario_actual.id).first()

    if not taller:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No se encontró un taller asociado al usuario autenticado.",
        )

    return taller


def _get_especialidad_or_404(db: Session, especialidad_id: int) -> Especialidad:
    especialidad = db.query(Especialidad).filter(Especialidad.id == especialidad_id).first()

    if not especialidad:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Especialidad no encontrada.",
        )

    return especialidad


def _get_tecnico_or_404(db: Session, tecnico_id: int) -> Tecnico:
    tecnico = (
        db.query(Tecnico)
        .options(
            joinedload(Tecnico.usuario),
            joinedload(Tecnico.taller),
            joinedload(Tecnico.especialidad),
        )
        .filter(Tecnico.id == tecnico_id)
        .first()
    )

    if not tecnico:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Técnico no encontrado.",
        )

    return tecnico


def _generar_codigo_tecnico_unico(db: Session) -> str:
    ultimo_tecnico = db.query(Tecnico).order_by(Tecnico.id.desc()).first()
    siguiente_numero = 1 if not ultimo_tecnico else ultimo_tecnico.id + 1

    while True:
        codigo = f"TEC-{siguiente_numero:04d}"
        existe = db.query(Tecnico).filter(Tecnico.codigo_tecnico == codigo).first()

        if not existe:
            return codigo

        siguiente_numero += 1


def _validar_disponibilidad_tecnico_con_taller(tecnico: Tecnico, nuevo_disponible: bool) -> None:
    if nuevo_disponible is not True:
        return

    if not tecnico.taller:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El técnico no tiene un taller asociado.",
        )

    if not tecnico.taller.activo:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El técnico no puede marcarse como disponible porque su taller está inactivo.",
        )

    if (tecnico.taller.estado_aprobacion or "").strip().lower() != "aprobado":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El técnico no puede marcarse como disponible porque su taller aún no está aprobado.",
        )

    if not tecnico.taller.disponible:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El técnico no puede marcarse como disponible mientras su taller esté no disponible.",
        )


def listar_tecnicos(db: Session, usuario_actual: Usuario | None = None):
    tecnicos = (
        db.query(Tecnico)
        .options(
            joinedload(Tecnico.usuario),
            joinedload(Tecnico.taller),
            joinedload(Tecnico.especialidad),
        )
        .order_by(Tecnico.id.asc())
        .all()
    )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id if usuario_actual else None,
        accion="listar",
        modulo="tecnicos",
        descripcion="Se consultó el listado general de técnicos",
        metodo_http="GET",
        ruta="/tecnicos/",
        estado="exito",
    )
    db.commit()

    return tecnicos


def listar_tecnicos_de_mi_taller(
    db: Session,
    usuario_actual: Usuario,
):
    taller = _get_taller_by_user(db, usuario_actual)

    tecnicos = (
        db.query(Tecnico)
        .options(
            joinedload(Tecnico.usuario),
            joinedload(Tecnico.especialidad),
            joinedload(Tecnico.taller),
        )
        .filter(Tecnico.taller_id == taller.id)
        .order_by(Tecnico.id.asc())
        .all()
    )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id,
        accion="listar",
        modulo="tecnicos",
        descripcion=f"Se consultó el listado de técnicos del taller ID {taller.id}",
        metodo_http="GET",
        ruta="/tecnicos/mi-taller",
        estado="exito",
    )
    db.commit()

    return tecnicos


def listar_tecnicos_por_taller(
    db: Session,
    taller_id: int,
    usuario_actual: Usuario | None = None,
):
    tecnicos = (
        db.query(Tecnico)
        .options(
            joinedload(Tecnico.usuario),
            joinedload(Tecnico.especialidad),
            joinedload(Tecnico.taller),
        )
        .filter(Tecnico.taller_id == taller_id)
        .order_by(Tecnico.id.asc())
        .all()
    )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id if usuario_actual else None,
        accion="listar",
        modulo="tecnicos",
        descripcion=f"Se consultó el listado de técnicos del taller ID {taller_id}",
        metodo_http="GET",
        ruta=f"/tecnicos/taller/{taller_id}",
        estado="exito",
    )
    db.commit()

    return tecnicos


def obtener_tecnico_por_id(
    db: Session,
    tecnico_id: int,
    usuario_actual: Usuario | None = None,
):
    tecnico = _get_tecnico_or_404(db, tecnico_id)

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id if usuario_actual else None,
        accion="ver_detalle",
        modulo="tecnicos",
        descripcion=f"Se consultó el detalle del técnico ID {tecnico_id}",
        metodo_http="GET",
        ruta=f"/tecnicos/{tecnico_id}",
        estado="exito",
    )
    db.commit()

    return tecnico


def obtener_usuario_de_tecnico(
    db: Session,
    tecnico_id: int,
    usuario_actual: Usuario | None = None,
):
    tecnico = _get_tecnico_or_404(db, tecnico_id)

    if not tecnico.usuario:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="El técnico no tiene un usuario asociado.",
        )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id if usuario_actual else None,
        accion="ver_usuario",
        modulo="tecnicos",
        descripcion=f"Se consultó el usuario asociado al técnico ID {tecnico_id}",
        metodo_http="GET",
        ruta=f"/tecnicos/{tecnico_id}/usuario",
        estado="exito",
    )
    db.commit()

    return {
        "tecnico": tecnico,
        "usuario": tecnico.usuario,
    }


def obtener_mi_perfil_tecnico(
    db: Session,
    usuario_actual: Usuario,
):
    tecnico = (
        db.query(Tecnico)
        .options(
            joinedload(Tecnico.usuario),
            joinedload(Tecnico.taller),
            joinedload(Tecnico.especialidad),
        )
        .filter(Tecnico.usuario_id == usuario_actual.id)
        .first()
    )

    if not tecnico:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No se encontró un perfil técnico asociado al usuario autenticado.",
        )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id,
        accion="ver_perfil",
        modulo="tecnicos",
        descripcion=f"El técnico ID {tecnico.id} consultó su perfil",
        metodo_http="GET",
        ruta="/tecnicos/me",
        estado="exito",
    )
    db.commit()

    return tecnico


def crear_tecnico(
    db: Session,
    usuario_actual: Usuario,
    usuario_id: int,
    especialidad_id: int | None = None,
    observaciones: str | None = None,
    disponible: bool = True,
    activo: bool = True,
):
    taller = _get_taller_by_user(db, usuario_actual)

    usuario = db.query(Usuario).filter(Usuario.id == usuario_id).first()

    if not usuario:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado.",
        )

    tecnico_existente = db.query(Tecnico).filter(Tecnico.usuario_id == usuario_id).first()

    if tecnico_existente:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Ese usuario ya está registrado como técnico.",
        )

    if especialidad_id is not None:
        _get_especialidad_or_404(db, especialidad_id)

    tecnico_temporal = Tecnico(
        taller=taller,
        disponible=disponible,
    )
    _validar_disponibilidad_tecnico_con_taller(tecnico_temporal, disponible)

    codigo_tecnico = _generar_codigo_tecnico_unico(db)

    tecnico = Tecnico(
        usuario_id=usuario.id,
        taller_id=taller.id,
        codigo_tecnico=codigo_tecnico,
        especialidad_id=especialidad_id,
        observaciones=observaciones.strip() if observaciones else None,
        disponible=disponible,
        activo=activo,
        fecha_registro=datetime.utcnow(),
        fecha_actualizacion=datetime.utcnow(),
    )

    db.add(tecnico)

    rol_tecnico = db.query(Rol).filter(Rol.nombre == "Tecnico").first()
    if rol_tecnico:
        ya_tiene_rol = (
            db.query(UsuarioRol)
            .filter(
                UsuarioRol.usuario_id == usuario.id,
                UsuarioRol.rol_id == rol_tecnico.id,
            )
            .first()
        )

        if not ya_tiene_rol:
            db.add(
                UsuarioRol(
                    usuario_id=usuario.id,
                    rol_id=rol_tecnico.id,
                )
            )

    try:
        db.flush()

        registrar_bitacora(
            db=db,
            usuario_id=usuario_actual.id,
            accion="crear",
            modulo="tecnicos",
            descripcion=f"Se creó el técnico '{codigo_tecnico}' para el usuario ID {usuario.id}",
            metodo_http="POST",
            ruta="/tecnicos/",
            estado="exito",
        )

        db.commit()
        db.refresh(tecnico)

    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No se pudo crear el técnico porque el código generado ya existe. Intenta nuevamente.",
        )
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error creando técnico: {str(e)}",
        )

    return (
        db.query(Tecnico)
        .options(
            joinedload(Tecnico.usuario),
            joinedload(Tecnico.taller),
            joinedload(Tecnico.especialidad),
        )
        .filter(Tecnico.id == tecnico.id)
        .first()
    )


def crear_tecnico_completo(
    db: Session,
    usuario_actual: Usuario,
    username: str,
    email: str,
    password: str,
    nombres: str,
    apellidos: str | None = None,
    celular: str | None = None,
    ci: str | None = None,
    direccion: str | None = None,
    especialidad_id: int | None = None,
    observaciones: str | None = None,
    disponible: bool = True,
    activo: bool = True,
):
    taller = _get_taller_by_user(db, usuario_actual)

    username_limpio = username.strip()
    email_limpio = email.strip().lower()
    nombres_limpio = nombres.strip()
    apellidos_limpio = apellidos.strip() if apellidos else None
    celular_limpio = celular.strip() if celular else None
    ci_limpio = ci.strip() if ci else None
    direccion_limpia = direccion.strip() if direccion else None

    if not username_limpio:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El username es obligatorio.",
        )

    if not email_limpio:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El email es obligatorio.",
        )

    if not password or not password.strip():
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="La contraseña es obligatoria.",
        )

    if not nombres_limpio:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Los nombres son obligatorios.",
        )

    usuario_por_username = db.query(Usuario).filter(Usuario.username == username_limpio).first()
    if usuario_por_username:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El username ya está en uso.",
        )

    usuario_por_email = db.query(Usuario).filter(Usuario.email == email_limpio).first()
    if usuario_por_email:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El email ya está registrado.",
        )

    if ci_limpio:
        usuario_por_ci = db.query(Usuario).filter(Usuario.ci == ci_limpio).first()
        if usuario_por_ci:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="La cédula de identidad ya está registrada.",
            )

    tecnico_existente_username = (
        db.query(Tecnico)
        .join(Usuario, Tecnico.usuario_id == Usuario.id)
        .filter(Usuario.username == username_limpio)
        .first()
    )
    if tecnico_existente_username:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Ya existe un técnico con ese username.",
        )

    if especialidad_id is not None:
        _get_especialidad_or_404(db, especialidad_id)

    tecnico_temporal = Tecnico(
        taller=taller,
        disponible=disponible,
    )
    _validar_disponibilidad_tecnico_con_taller(tecnico_temporal, disponible)

    codigo_tecnico = _generar_codigo_tecnico_unico(db)

    nuevo_usuario = Usuario(
        username=username_limpio,
        email=email_limpio,
        password_hash=hash_password(password),
        nombres=nombres_limpio,
        apellidos=apellidos_limpio,
        celular=celular_limpio,
        ci=ci_limpio,
        direccion=direccion_limpia,
        activo=activo,
        email_verificado=True,
        requiere_cambio_password=False,
        fecha_registro=datetime.utcnow(),
    )

    db.add(nuevo_usuario)
    db.flush()

    rol_tecnico = db.query(Rol).filter(Rol.nombre == "Tecnico").first()
    if rol_tecnico:
        ya_tiene_rol = (
            db.query(UsuarioRol)
            .filter(
                UsuarioRol.usuario_id == nuevo_usuario.id,
                UsuarioRol.rol_id == rol_tecnico.id,
            )
            .first()
        )

        if not ya_tiene_rol:
            db.add(
                UsuarioRol(
                    usuario_id=nuevo_usuario.id,
                    rol_id=rol_tecnico.id,
                )
            )

    nuevo_tecnico = Tecnico(
        usuario_id=nuevo_usuario.id,
        taller_id=taller.id,
        codigo_tecnico=codigo_tecnico,
        especialidad_id=especialidad_id,
        observaciones=observaciones.strip() if observaciones else None,
        disponible=disponible,
        activo=activo,
        fecha_registro=datetime.utcnow(),
        fecha_actualizacion=datetime.utcnow(),
    )

    db.add(nuevo_tecnico)

    try:
        db.flush()

        registrar_bitacora(
            db=db,
            usuario_id=usuario_actual.id,
            accion="crear_completo",
            modulo="tecnicos",
            descripcion=f"Se creó el técnico completo '{codigo_tecnico}' con usuario '{username_limpio}'",
            metodo_http="POST",
            ruta="/tecnicos/registro-completo",
            estado="exito",
        )

        db.commit()
        db.refresh(nuevo_tecnico)

    except IntegrityError as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"No se pudo completar el registro del técnico: {str(e)}",
        )
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error creando técnico completo: {str(e)}",
        )

    return (
        db.query(Tecnico)
        .options(
            joinedload(Tecnico.usuario),
            joinedload(Tecnico.taller),
            joinedload(Tecnico.especialidad),
        )
        .filter(Tecnico.id == nuevo_tecnico.id)
        .first()
    )


def actualizar_tecnico(
    db: Session,
    tecnico_id: int,
    usuario_actual: Usuario,
    especialidad_id: int | None = None,
    observaciones: str | None = None,
    disponible: bool | None = None,
    activo: bool | None = None,
):
    tecnico = _get_tecnico_or_404(db, tecnico_id)
    taller = _get_taller_by_user(db, usuario_actual)

    if tecnico.taller_id != taller.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para actualizar este técnico.",
        )

    especialidad_anterior = tecnico.especialidad_id
    disponible_anterior = tecnico.disponible
    activo_anterior = tecnico.activo

    if especialidad_id is not None:
        _get_especialidad_or_404(db, especialidad_id)

    if disponible is not None:
        _validar_disponibilidad_tecnico_con_taller(tecnico, disponible)
        tecnico.disponible = disponible

    if activo is not None:
        tecnico.activo = activo

    if especialidad_id is not None:
        tecnico.especialidad_id = especialidad_id

    if observaciones is not None:
        tecnico.observaciones = observaciones.strip() if observaciones else None

    tecnico.fecha_actualizacion = datetime.utcnow()

    try:
        registrar_bitacora(
            db=db,
            usuario_id=usuario_actual.id,
            accion="actualizar",
            modulo="tecnicos",
            descripcion=(
                f"Se actualizó el técnico ID {tecnico.id}. "
                f"Especialidad anterior: {especialidad_anterior}, nueva: {tecnico.especialidad_id}. "
                f"Disponible anterior: {disponible_anterior}, nuevo: {tecnico.disponible}. "
                f"Activo anterior: {activo_anterior}, nuevo: {tecnico.activo}."
            ),
            metodo_http="PATCH",
            ruta=f"/tecnicos/{tecnico.id}",
            estado="exito",
        )

        db.commit()
        db.refresh(tecnico)

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error actualizando técnico: {str(e)}",
        )

    return (
        db.query(Tecnico)
        .options(
            joinedload(Tecnico.usuario),
            joinedload(Tecnico.taller),
            joinedload(Tecnico.especialidad),
        )
        .filter(Tecnico.id == tecnico.id)
        .first()
    )


def actualizar_disponibilidad_tecnico(
    db: Session,
    tecnico_id: int,
    usuario_actual: Usuario,
    disponible: bool,
):
    tecnico = _get_tecnico_or_404(db, tecnico_id)
    taller = _get_taller_by_user(db, usuario_actual)

    if tecnico.taller_id != taller.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para actualizar la disponibilidad de este técnico.",
        )

    disponible_anterior = tecnico.disponible

    _validar_disponibilidad_tecnico_con_taller(tecnico, disponible)

    tecnico.disponible = disponible
    tecnico.fecha_actualizacion = datetime.utcnow()

    try:
        registrar_bitacora(
            db=db,
            usuario_id=usuario_actual.id,
            accion="actualizar_disponibilidad",
            modulo="tecnicos",
            descripcion=(
                f"Se actualizó la disponibilidad del técnico ID {tecnico.id}. "
                f"Antes: {disponible_anterior}. Ahora: {disponible}."
            ),
            metodo_http="PATCH",
            ruta=f"/tecnicos/{tecnico.id}/disponibilidad",
            estado="exito",
        )

        db.commit()
        db.refresh(tecnico)

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error actualizando disponibilidad del técnico: {str(e)}",
        )

    return (
        db.query(Tecnico)
        .options(
            joinedload(Tecnico.usuario),
            joinedload(Tecnico.taller),
            joinedload(Tecnico.especialidad),
        )
        .filter(Tecnico.id == tecnico.id)
        .first()
    )


def eliminar_tecnico(
    db: Session,
    tecnico_id: int,
    usuario_actual: Usuario,
):
    tecnico = _get_tecnico_or_404(db, tecnico_id)
    taller = _get_taller_by_user(db, usuario_actual)

    if tecnico.taller_id != taller.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permisos para eliminar este técnico.",
        )

    codigo = tecnico.codigo_tecnico

    try:
        db.delete(tecnico)

        registrar_bitacora(
            db=db,
            usuario_id=usuario_actual.id,
            accion="eliminar",
            modulo="tecnicos",
            descripcion=f"Se eliminó el técnico '{codigo}' ID {tecnico_id}",
            metodo_http="DELETE",
            ruta=f"/tecnicos/{tecnico_id}",
            estado="exito",
        )

        db.commit()

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error eliminando técnico: {str(e)}",
        )

    return {"message": "Técnico eliminado correctamente."}


def actualizar_mi_ubicacion_tecnico(
    db: Session,
    usuario_actual: Usuario,
    latitud_actual: float,
    longitud_actual: float,
):
    tecnico = (
        db.query(Tecnico)
        .options(
            joinedload(Tecnico.usuario),
            joinedload(Tecnico.taller),
            joinedload(Tecnico.especialidad),
        )
        .filter(Tecnico.usuario_id == usuario_actual.id)
        .first()
    )

    if not tecnico:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No se encontró un perfil técnico asociado al usuario autenticado.",
        )

    tecnico.latitud_actual = latitud_actual
    tecnico.longitud_actual = longitud_actual
    tecnico.fecha_ultima_ubicacion = datetime.utcnow()
    tecnico.fecha_actualizacion = datetime.utcnow()

    try:
        registrar_bitacora(
            db=db,
            usuario_id=usuario_actual.id,
            accion="actualizar_ubicacion",
            modulo="tecnicos",
            descripcion=f"El técnico ID {tecnico.id} actualizó su ubicación",
            metodo_http="PATCH",
            ruta="/tecnicos/me/ubicacion",
            estado="exito",
        )

        db.commit()
        db.refresh(tecnico)

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error actualizando ubicación del técnico: {str(e)}",
        )

    return tecnico