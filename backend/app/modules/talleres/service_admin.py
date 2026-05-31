import math
from typing import Optional

from fastapi import HTTPException, status
from sqlalchemy import or_
from sqlalchemy.orm import Session, joinedload

from app.modules.talleres.model import Taller
from app.modules.talleres.schema import (
    TallerAdminListResponse,
    TallerAdminDetailResponse,
    TallerAdminUpdateRequest,
    TallerCambiarEstadoRequest,
    TallerActualizarComisionRequest,
    TallerAdminRechazarRequest,
)
from app.modules.usuarios.model import Usuario
from app.utils.bitacora import registrar_bitacora


def _base_taller_query(db: Session):
    return db.query(Taller).options(
        joinedload(Taller.usuario).joinedload(Usuario.roles)
    )


def _normalizar_texto(valor: Optional[str]) -> Optional[str]:
    if valor is None:
        return None
    valor = valor.strip()
    return valor if valor else None


def _obtener_taller_o_404(db: Session, taller_id: int) -> Taller:
    taller = _base_taller_query(db).filter(Taller.id == taller_id).first()

    if not taller:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Taller no encontrado",
        )

    return taller


def listar_talleres_admin(
    db: Session,
    page: int = 1,
    size: int = 10,
    search: Optional[str] = None,
    estado_aprobacion: Optional[str] = None,
    activo: Optional[bool] = None,
    usuario_actual: Optional[Usuario] = None,
) -> TallerAdminListResponse:
    query = _base_taller_query(db)

    if search:
        search = search.strip()
        query = query.join(Taller.usuario).filter(
            or_(
                Taller.nombre.ilike(f"%{search}%"),
                Taller.descripcion.ilike(f"%{search}%"),
                Taller.direccion_taller.ilike(f"%{search}%"),
                Usuario.username.ilike(f"%{search}%"),
                Usuario.email.ilike(f"%{search}%"),
                Usuario.nombres.ilike(f"%{search}%"),
                Usuario.apellidos.ilike(f"%{search}%"),
                Usuario.ci.ilike(f"%{search}%"),
                Usuario.celular.ilike(f"%{search}%"),
            )
        )

    if estado_aprobacion:
        query = query.filter(Taller.estado_aprobacion == estado_aprobacion.strip().lower())

    if activo is not None:
        query = query.filter(Taller.activo == activo)

    total = query.count()
    pages = math.ceil(total / size) if total > 0 else 1

    items = (
        query.order_by(Taller.id.desc())
        .offset((page - 1) * size)
        .limit(size)
        .all()
    )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id if usuario_actual else None,
        accion="listar",
        modulo="admin_talleres",
        descripcion="Se consultó el listado administrativo de talleres",
        metodo_http="GET",
        ruta="/admin/talleres",
        estado="exito",
    )
    db.commit()

    return TallerAdminListResponse(
        items=items,
        total=total,
        page=page,
        size=size,
        pages=pages,
    )


def obtener_taller_admin_por_id(
    db: Session,
    taller_id: int,
    usuario_actual: Optional[Usuario] = None,
) -> TallerAdminDetailResponse:
    taller = _obtener_taller_o_404(db, taller_id)

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id if usuario_actual else None,
        accion="ver_detalle",
        modulo="admin_talleres",
        descripcion=f"Se consultó el detalle del taller ID {taller_id}",
        metodo_http="GET",
        ruta=f"/admin/talleres/{taller_id}",
        estado="exito",
    )
    db.commit()

    return taller


def actualizar_taller_admin(
    db: Session,
    taller_id: int,
    payload: TallerAdminUpdateRequest,
    usuario_actual: Optional[Usuario] = None,
) -> TallerAdminDetailResponse:
    taller = _obtener_taller_o_404(db, taller_id)
    data = payload.model_dump(exclude_unset=True)

    nombre_anterior = taller.nombre
    estado_anterior = taller.estado_aprobacion
    activo_anterior = taller.activo
    disponible_anterior = taller.disponible

    if "nombre" in data:
        data["nombre"] = _normalizar_texto(data["nombre"])

    if "descripcion" in data:
        data["descripcion"] = _normalizar_texto(data["descripcion"])

    if "direccion_taller" in data:
        data["direccion_taller"] = _normalizar_texto(data["direccion_taller"])

    if "disponible" in data and data["disponible"] is True:
        if not taller.activo:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="No se puede marcar como disponible un taller inactivo",
            )

        if (taller.estado_aprobacion or "").strip().lower() != "aprobado":
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="No se puede marcar como disponible un taller no aprobado",
            )

    for field, value in data.items():
        setattr(taller, field, value)

    try:
        registrar_bitacora(
            db=db,
            usuario_id=usuario_actual.id if usuario_actual else None,
            accion="actualizar",
            modulo="admin_talleres",
            descripcion=(
                f"Se actualizó el taller ID {taller.id}. "
                f"Nombre anterior: {nombre_anterior}. "
                f"Estado anterior: {estado_anterior}. "
                f"Activo anterior: {activo_anterior}. "
                f"Disponible anterior: {disponible_anterior}."
            ),
            metodo_http="PATCH",
            ruta=f"/admin/talleres/{taller.id}",
            estado="exito",
        )

        db.commit()
        db.refresh(taller)
        return _obtener_taller_o_404(db, taller.id)

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error actualizando taller: {str(e)}",
        )


def aprobar_taller_admin(
    db: Session,
    taller_id: int,
    usuario_actual: Optional[Usuario] = None,
) -> TallerAdminDetailResponse:
    taller = _obtener_taller_o_404(db, taller_id)

    try:
        taller.estado_aprobacion = "aprobado"
        taller.activo = True

        registrar_bitacora(
            db=db,
            usuario_id=usuario_actual.id if usuario_actual else None,
            accion="aprobar",
            modulo="admin_talleres",
            descripcion=f"Se aprobó el taller '{taller.nombre}' con ID {taller.id}",
            metodo_http="PATCH",
            ruta=f"/admin/talleres/{taller.id}/aprobar",
            estado="exito",
        )

        db.commit()
        db.refresh(taller)

        return _obtener_taller_o_404(db, taller.id)

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error aprobando taller: {str(e)}",
        )


def rechazar_taller_admin(
    db: Session,
    taller_id: int,
    payload: TallerAdminRechazarRequest,
    usuario_actual: Optional[Usuario] = None,
) -> TallerAdminDetailResponse:
    taller = _obtener_taller_o_404(db, taller_id)

    try:
        taller.estado_aprobacion = "rechazado"
        taller.activo = False
        taller.disponible = False

        motivo = payload.motivo

        registrar_bitacora(
            db=db,
            usuario_id=usuario_actual.id if usuario_actual else None,
            accion="rechazar",
            modulo="admin_talleres",
            descripcion=(
                f"Se rechazó el taller '{taller.nombre}' con ID {taller.id}. "
                f"Motivo: {motivo or 'Sin motivo especificado'}"
            ),
            metodo_http="PATCH",
            ruta=f"/admin/talleres/{taller.id}/rechazar",
            estado="exito",
        )

        db.commit()
        db.refresh(taller)

        return _obtener_taller_o_404(db, taller.id)

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error rechazando taller: {str(e)}",
        )


def cambiar_estado_taller_admin(
    db: Session,
    taller_id: int,
    payload: TallerCambiarEstadoRequest,
    usuario_actual: Optional[Usuario] = None,
) -> TallerAdminDetailResponse:
    taller = _obtener_taller_o_404(db, taller_id)

    try:
        estado_anterior = taller.activo
        disponible_anterior = taller.disponible

        taller.activo = payload.activo

        if not payload.activo:
            taller.disponible = False

        registrar_bitacora(
            db=db,
            usuario_id=usuario_actual.id if usuario_actual else None,
            accion="cambiar_estado",
            modulo="admin_talleres",
            descripcion=(
                f"Se cambió el estado del taller ID {taller.id}. "
                f"Activo anterior: {estado_anterior}. "
                f"Activo nuevo: {payload.activo}. "
                f"Disponible anterior: {disponible_anterior}. "
                f"Disponible nuevo: {taller.disponible}."
            ),
            metodo_http="PATCH",
            ruta=f"/admin/talleres/{taller.id}/estado",
            estado="exito",
        )

        db.commit()
        db.refresh(taller)

        return _obtener_taller_o_404(db, taller.id)

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error cambiando estado del taller: {str(e)}",
        )


def actualizar_comision_taller_admin(
    db: Session,
    taller_id: int,
    payload: TallerActualizarComisionRequest,
    usuario_actual: Optional[Usuario] = None,
) -> TallerAdminDetailResponse:
    taller = _obtener_taller_o_404(db, taller_id)

    try:
        comision_anterior = taller.comision_pct
        taller.comision_pct = payload.comision_pct

        registrar_bitacora(
            db=db,
            usuario_id=usuario_actual.id if usuario_actual else None,
            accion="actualizar_comision",
            modulo="admin_talleres",
            descripcion=(
                f"Se actualizó la comisión del taller ID {taller.id}. "
                f"Comisión anterior: {comision_anterior}. "
                f"Comisión nueva: {payload.comision_pct}."
            ),
            metodo_http="PATCH",
            ruta=f"/admin/talleres/{taller.id}/comision",
            estado="exito",
        )

        db.commit()
        db.refresh(taller)

        return _obtener_taller_o_404(db, taller.id)

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error actualizando comisión del taller: {str(e)}",
        )