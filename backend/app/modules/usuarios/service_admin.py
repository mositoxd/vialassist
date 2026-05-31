import math
from typing import Optional

from fastapi import HTTPException, status
from sqlalchemy import or_
from sqlalchemy.orm import Session, joinedload

from app.modules.auth.security import hash_password
from app.modules.usuarios.model import Usuario, Rol, UsuarioRol
from app.modules.usuarios.schema import (
    UsuarioResponse,
    UsuarioAdminCreate,
    UsuarioAdminUpdate,
    UsuarioListResponse,
    MessageResponse,
    RolListResponse,
)
from app.utils.bitacora import registrar_bitacora


def _base_usuario_query(db: Session):
    return db.query(Usuario).options(
        joinedload(Usuario.roles).joinedload(UsuarioRol.rol)
    )


def _normalizar_texto(valor: Optional[str]) -> Optional[str]:
    if valor is None:
        return None
    valor = valor.strip()
    return valor if valor else None


def _obtener_usuario_o_404(db: Session, usuario_id: int) -> Usuario:
    usuario = _base_usuario_query(db).filter(Usuario.id == usuario_id).first()

    if not usuario:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado",
        )

    return usuario


def _validar_roles(db: Session, roles_ids: list[int]) -> list[Rol]:
    if not roles_ids:
        return []

    roles = db.query(Rol).filter(Rol.id.in_(roles_ids)).all()

    if len(roles) != len(set(roles_ids)):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Uno o más roles no existen",
        )

    return roles


def listar_usuarios(
    db: Session,
    page: int = 1,
    size: int = 10,
    search: Optional[str] = None,
    activo: Optional[bool] = None,
    admin_usuario_id: Optional[int] = None,
) -> UsuarioListResponse:
    query = _base_usuario_query(db)

    if search:
        search = search.strip()
        query = query.filter(
            or_(
                Usuario.username.ilike(f"%{search}%"),
                Usuario.email.ilike(f"%{search}%"),
                Usuario.nombres.ilike(f"%{search}%"),
                Usuario.apellidos.ilike(f"%{search}%"),
                Usuario.ci.ilike(f"%{search}%"),
                Usuario.celular.ilike(f"%{search}%"),
            )
        )

    if activo is not None:
        query = query.filter(Usuario.activo == activo)

    total = query.count()
    pages = math.ceil(total / size) if total > 0 else 1

    items = (
        query.order_by(Usuario.id.desc())
        .offset((page - 1) * size)
        .limit(size)
        .all()
    )

    registrar_bitacora(
        db=db,
        usuario_id=admin_usuario_id,
        accion="listar",
        modulo="usuarios",
        descripcion="Listado de usuarios consultado",
        metodo_http="GET",
        ruta="/admin/usuarios",
        estado="exito",
    )
    db.commit()

    return UsuarioListResponse(
        items=items,
        total=total,
        page=page,
        size=size,
        pages=pages,
    )


def obtener_usuario_por_id(
    db: Session,
    usuario_id: int,
    admin_usuario_id: Optional[int] = None,
) -> UsuarioResponse:
    usuario = _obtener_usuario_o_404(db, usuario_id)

    registrar_bitacora(
        db=db,
        usuario_id=admin_usuario_id,
        accion="ver_detalle",
        modulo="usuarios",
        descripcion=f"Se consultó el detalle del usuario ID {usuario_id}",
        metodo_http="GET",
        ruta=f"/admin/usuarios/{usuario_id}",
        estado="exito",
    )
    db.commit()

    return usuario


def crear_usuario(
    db: Session,
    payload: UsuarioAdminCreate,
    admin_usuario_id: Optional[int] = None,
) -> UsuarioResponse:
    username = payload.username.strip().lower()
    email = payload.email.strip().lower()

    if " " in username:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El username no debe contener espacios",
        )

    existe_username = db.query(Usuario).filter(Usuario.username == username).first()
    if existe_username:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El username ya está registrado",
        )

    existe_email = db.query(Usuario).filter(Usuario.email == email).first()
    if existe_email:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El email ya está registrado",
        )

    if len(payload.password.encode("utf-8")) > 72:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="La contraseña no puede superar 72 bytes",
        )

    roles = _validar_roles(db, payload.roles_ids)

    usuario = Usuario(
        username=username,
        email=email,
        password_hash=hash_password(payload.password),
        nombres=_normalizar_texto(payload.nombres),
        apellidos=_normalizar_texto(payload.apellidos),
        celular=_normalizar_texto(payload.celular),
        ci=_normalizar_texto(payload.ci),
        direccion=_normalizar_texto(payload.direccion),
        foto_perfil=_normalizar_texto(payload.foto_perfil),
        activo=payload.activo,
        email_verificado=payload.email_verificado,
        requiere_cambio_password=payload.requiere_cambio_password,
    )

    try:
        db.add(usuario)
        db.flush()

        for rol in roles:
            db.add(
                UsuarioRol(
                    usuario_id=usuario.id,
                    rol_id=rol.id,
                )
            )

        registrar_bitacora(
            db=db,
            usuario_id=admin_usuario_id,
            accion="crear",
            modulo="usuarios",
            descripcion=f"Se creó el usuario '{usuario.username}' con ID {usuario.id}",
            metodo_http="POST",
            ruta="/admin/usuarios",
            estado="exito",
        )

        db.commit()
        db.refresh(usuario)

        return _obtener_usuario_o_404(db, usuario.id)

    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error creando usuario: {str(e)}",
        )


def actualizar_usuario(
    db: Session,
    usuario_id: int,
    payload: UsuarioAdminUpdate,
    admin_usuario_id: Optional[int] = None,
) -> UsuarioResponse:
    usuario = _obtener_usuario_o_404(db, usuario_id)
    data = payload.model_dump(exclude_unset=True)
    username_anterior = usuario.username

    if "username" in data and data["username"] is not None:
        nuevo_username = data["username"].strip().lower()

        if " " in nuevo_username:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="El username no debe contener espacios",
            )

        existe_username = (
            db.query(Usuario)
            .filter(Usuario.username == nuevo_username, Usuario.id != usuario_id)
            .first()
        )
        if existe_username:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="El username ya está en uso",
            )

        usuario.username = nuevo_username

    if "email" in data and data["email"] is not None:
        nuevo_email = data["email"].strip().lower()

        existe_email = (
            db.query(Usuario)
            .filter(Usuario.email == nuevo_email, Usuario.id != usuario_id)
            .first()
        )
        if existe_email:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="El email ya está en uso",
            )

        usuario.email = nuevo_email

    campos_texto = [
        "nombres",
        "apellidos",
        "celular",
        "ci",
        "direccion",
        "foto_perfil",
    ]

    for campo in campos_texto:
        if campo in data:
            setattr(usuario, campo, _normalizar_texto(data[campo]))

    campos_directos = [
        "activo",
        "email_verificado",
        "requiere_cambio_password",
    ]

    for campo in campos_directos:
        if campo in data:
            setattr(usuario, campo, data[campo])

    if "roles_ids" in data and data["roles_ids"] is not None:
        roles = _validar_roles(db, data["roles_ids"])

        db.query(UsuarioRol).filter(UsuarioRol.usuario_id == usuario.id).delete()

        for rol in roles:
            db.add(
                UsuarioRol(
                    usuario_id=usuario.id,
                    rol_id=rol.id,
                )
            )

    try:
        registrar_bitacora(
            db=db,
            usuario_id=admin_usuario_id,
            accion="actualizar",
            modulo="usuarios",
            descripcion=f"Se actualizó el usuario ID {usuario.id} ('{username_anterior}')",
            metodo_http="PATCH",
            ruta=f"/admin/usuarios/{usuario.id}",
            estado="exito",
        )

        db.commit()
        db.refresh(usuario)
        return _obtener_usuario_o_404(db, usuario.id)

    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error actualizando usuario: {str(e)}",
        )


def cambiar_estado_usuario(
    db: Session,
    usuario_id: int,
    activo: bool,
    admin_usuario_id: Optional[int] = None,
) -> UsuarioResponse:
    usuario = _obtener_usuario_o_404(db, usuario_id)

    try:
        usuario.activo = activo

        registrar_bitacora(
            db=db,
            usuario_id=admin_usuario_id,
            accion="cambiar_estado",
            modulo="usuarios",
            descripcion=(
                f"Se cambió el estado del usuario ID {usuario.id} a "
                f"{'activo' if activo else 'inactivo'}"
            ),
            metodo_http="PATCH",
            ruta=f"/admin/usuarios/{usuario.id}/estado",
            estado="exito",
        )

        db.commit()
        db.refresh(usuario)
        return _obtener_usuario_o_404(db, usuario.id)

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error cambiando estado del usuario: {str(e)}",
        )


def eliminar_usuario_logico(
    db: Session,
    usuario_id: int,
    admin_usuario_id: Optional[int] = None,
) -> MessageResponse:
    usuario = _obtener_usuario_o_404(db, usuario_id)

    try:
        usuario.activo = False

        registrar_bitacora(
            db=db,
            usuario_id=admin_usuario_id,
            accion="eliminar_logico",
            modulo="usuarios",
            descripcion=f"Se desactivó lógicamente el usuario ID {usuario.id}",
            metodo_http="DELETE",
            ruta=f"/admin/usuarios/{usuario.id}",
            estado="exito",
        )

        db.commit()

        return MessageResponse(
            message="Usuario desactivado correctamente"
        )

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error eliminando usuario: {str(e)}",
        )


def listar_roles_activos(
    db: Session,
    admin_usuario_id: Optional[int] = None,
) -> RolListResponse:
    roles = (
        db.query(Rol)
        .filter(Rol.activo == True)
        .order_by(Rol.nombre.asc())
        .all()
    )

    registrar_bitacora(
        db=db,
        usuario_id=admin_usuario_id,
        accion="listar_roles",
        modulo="usuarios",
        descripcion="Se consultó el listado de roles activos",
        metodo_http="GET",
        ruta="/admin/usuarios/roles",
        estado="exito",
    )
    db.commit()

    return RolListResponse(items=roles)