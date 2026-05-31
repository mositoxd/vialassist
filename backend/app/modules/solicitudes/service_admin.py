import math
from typing import Optional

from fastapi import HTTPException, status
from sqlalchemy import or_
from sqlalchemy.orm import Session, joinedload

from app.modules.solicitudes.model import SolicitudEmergencia
from app.modules.solicitudes.schema import (
    SolicitudAdminListResponse,
    SolicitudAdminListItem,
    SolicitudResponse,
    SolicitudUpdateEstado,
)
from app.modules.solicitudes.service import (
    _build_base_solicitud_query,
    actualizar_estado_solicitud,
)
from app.modules.usuarios.model import Usuario
from app.modules.talleres.model import Taller
from app.utils.bitacora import registrar_bitacora


def _base_admin_solicitud_query(db: Session):
    return (
        db.query(SolicitudEmergencia)
        .options(
            joinedload(SolicitudEmergencia.cliente),
            joinedload(SolicitudEmergencia.taller),
            joinedload(SolicitudEmergencia.vehiculo),
            joinedload(SolicitudEmergencia.historial),
            joinedload(SolicitudEmergencia.evidencias),
            joinedload(SolicitudEmergencia.asignacion),
            joinedload(SolicitudEmergencia.asignacion_tecnico),
            joinedload(SolicitudEmergencia.metricas),
            joinedload(SolicitudEmergencia.servicio_realizado),
            joinedload(SolicitudEmergencia.cobro),
        )
    )


def _obtener_solicitud_admin_o_404(
    db: Session,
    solicitud_id: int,
) -> SolicitudEmergencia:
    solicitud = (
        _build_base_solicitud_query(db)
        .filter(SolicitudEmergencia.id == solicitud_id)
        .first()
    )

    if not solicitud:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Solicitud no encontrada",
        )

    return solicitud


def listar_solicitudes_admin(
    db: Session,
    page: int = 1,
    size: int = 10,
    search: Optional[str] = None,
    estado: Optional[str] = None,
    estado_asignacion: Optional[str] = None,
    prioridad: Optional[str] = None,
    activo: Optional[bool] = None,
    usuario_actual: Optional[Usuario] = None,
) -> SolicitudAdminListResponse:
    query = _base_admin_solicitud_query(db)

    if search:
        search = search.strip()

        query = query.join(
            Usuario,
            SolicitudEmergencia.cliente_id == Usuario.id,
        ).outerjoin(
            Taller,
            SolicitudEmergencia.taller_id == Taller.id,
        ).filter(
            or_(
                SolicitudEmergencia.titulo.ilike(f"%{search}%"),
                SolicitudEmergencia.descripcion.ilike(f"%{search}%"),
                SolicitudEmergencia.direccion_referencia.ilike(f"%{search}%"),
                SolicitudEmergencia.tipo_problema_reportado.ilike(f"%{search}%"),
                SolicitudEmergencia.clasificacion_ia.ilike(f"%{search}%"),
                Usuario.username.ilike(f"%{search}%"),
                Usuario.email.ilike(f"%{search}%"),
                Usuario.nombres.ilike(f"%{search}%"),
                Usuario.apellidos.ilike(f"%{search}%"),
                Taller.nombre.ilike(f"%{search}%"),
            )
        )

    if estado:
        query = query.filter(SolicitudEmergencia.estado == estado.strip().lower())

    if estado_asignacion:
        query = query.filter(
            SolicitudEmergencia.estado_asignacion == estado_asignacion.strip().lower()
        )

    if prioridad:
        query = query.filter(SolicitudEmergencia.prioridad == prioridad.strip().lower())

    if activo is not None:
        query = query.filter(SolicitudEmergencia.activo == activo)

    total = query.count()
    pages = math.ceil(total / size) if total > 0 else 1

    resultados = (
        query.order_by(SolicitudEmergencia.fecha_reporte.desc())
        .offset((page - 1) * size)
        .limit(size)
        .all()
    )

    items: list[SolicitudAdminListItem] = []

    for solicitud in resultados:
        cliente_nombre = None
        if solicitud.cliente:
            nombre = f"{solicitud.cliente.nombres or ''} {solicitud.cliente.apellidos or ''}".strip()
            cliente_nombre = nombre or solicitud.cliente.username or solicitud.cliente.email

        taller_nombre = solicitud.taller.nombre if solicitud.taller else None

        items.append(
            SolicitudAdminListItem(
                id=solicitud.id,
                titulo=solicitud.titulo,
                descripcion=solicitud.descripcion,
                estado=solicitud.estado,
                estado_asignacion=solicitud.estado_asignacion,
                prioridad=solicitud.prioridad,
                clasificacion_ia=solicitud.clasificacion_ia,
                latitud=solicitud.latitud,
                longitud=solicitud.longitud,
                direccion_referencia=solicitud.direccion_referencia,
                fecha_reporte=solicitud.fecha_reporte,
                cliente_nombre=cliente_nombre,
                taller_nombre=taller_nombre,
            )
        )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id if usuario_actual else None,
        accion="listar",
        modulo="admin_solicitudes",
        descripcion="Se consultó el listado administrativo de solicitudes",
        metodo_http="GET",
        ruta="/admin/solicitudes",
        estado="exito",
    )
    db.commit()

    return SolicitudAdminListResponse(
        total=total,
        page=page,
        size=size,
        items=items,
    )


def obtener_solicitud_admin_por_id(
    db: Session,
    solicitud_id: int,
    usuario_actual: Optional[Usuario] = None,
) -> SolicitudResponse:
    solicitud = _obtener_solicitud_admin_o_404(db, solicitud_id)

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id if usuario_actual else None,
        accion="ver_detalle",
        modulo="admin_solicitudes",
        descripcion=f"Se consultó el detalle administrativo de la solicitud ID {solicitud_id}",
        metodo_http="GET",
        ruta=f"/admin/solicitudes/{solicitud_id}",
        estado="exito",
    )
    db.commit()

    return solicitud


async def actualizar_estado_solicitud_admin(
    db: Session,
    solicitud_id: int,
    payload: SolicitudUpdateEstado,
    usuario_actual: Usuario,
) -> SolicitudResponse:
    solicitud = _obtener_solicitud_admin_o_404(db, solicitud_id)
    estado_anterior = solicitud.estado

    resultado = await actualizar_estado_solicitud(
        db=db,
        solicitud_id=solicitud.id,
        payload=payload,
        usuario_actual=usuario_actual,
    )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id,
        accion="actualizar_estado",
        modulo="admin_solicitudes",
        descripcion=(
            f"Se actualizó el estado de la solicitud ID {solicitud_id}. "
            f"Antes: {estado_anterior}. Ahora: {payload.estado}"
        ),
        metodo_http="PATCH",
        ruta=f"/admin/solicitudes/{solicitud_id}/estado",
        estado="exito",
        auto_commit=True,
    )

    return resultado