import math
from typing import Optional

from fastapi import HTTPException, status
from sqlalchemy import or_
from sqlalchemy.orm import Session, joinedload

from app.modules.solicitudes.model import HistorialSolicitud, SolicitudEmergencia
from app.modules.solicitudes.schema import (
    HistorialSolicitudAdminItem,
    HistorialSolicitudAdminListResponse,
    SolicitudTrazabilidadDetalleResponse,
    HistorialSolicitudDetalleResponse,
)
from app.modules.usuarios.model import Usuario
from app.modules.talleres.model import Taller
from app.utils.bitacora import registrar_bitacora


def _base_historial_query(db: Session):
    return (
        db.query(HistorialSolicitud)
        .options(
            joinedload(HistorialSolicitud.usuario),
            joinedload(HistorialSolicitud.solicitud).joinedload(SolicitudEmergencia.cliente),
            joinedload(HistorialSolicitud.solicitud).joinedload(SolicitudEmergencia.taller),
        )
    )


def listar_trazabilidad_admin(
    db: Session,
    page: int = 1,
    size: int = 10,
    search: Optional[str] = None,
    solicitud_id: Optional[int] = None,
    accion: Optional[str] = None,
    estado_nuevo: Optional[str] = None,
    usuario_id: Optional[int] = None,
    usuario_actual: Optional[Usuario] = None,
) -> HistorialSolicitudAdminListResponse:
    query = _base_historial_query(db)

    if solicitud_id is not None:
        query = query.filter(HistorialSolicitud.solicitud_id == solicitud_id)

    if accion:
        query = query.filter(HistorialSolicitud.accion == accion.strip())

    if estado_nuevo:
        query = query.filter(HistorialSolicitud.estado_nuevo == estado_nuevo.strip().lower())

    if usuario_id is not None:
        query = query.filter(HistorialSolicitud.usuario_id == usuario_id)

    if search:
        search = search.strip()

        query = query.join(
            SolicitudEmergencia,
            HistorialSolicitud.solicitud_id == SolicitudEmergencia.id,
        ).outerjoin(
            Usuario,
            HistorialSolicitud.usuario_id == Usuario.id,
        ).outerjoin(
            Taller,
            SolicitudEmergencia.taller_id == Taller.id,
        ).filter(
            or_(
                SolicitudEmergencia.titulo.ilike(f"%{search}%"),
                SolicitudEmergencia.descripcion.ilike(f"%{search}%"),
                Usuario.username.ilike(f"%{search}%"),
                Usuario.email.ilike(f"%{search}%"),
                Usuario.nombres.ilike(f"%{search}%"),
                Usuario.apellidos.ilike(f"%{search}%"),
                HistorialSolicitud.accion.ilike(f"%{search}%"),
                HistorialSolicitud.observacion.ilike(f"%{search}%"),
                HistorialSolicitud.estado_nuevo.ilike(f"%{search}%"),
                Taller.nombre.ilike(f"%{search}%"),
            )
        )

    total = query.count()
    pages = math.ceil(total / size) if total > 0 else 1

    items_db = (
        query.order_by(HistorialSolicitud.fecha.desc())
        .offset((page - 1) * size)
        .limit(size)
        .all()
    )

    items: list[HistorialSolicitudAdminItem] = []

    for item in items_db:
        solicitud = item.solicitud
        usuario = item.usuario

        cliente_nombre = None
        taller_nombre = None
        usuario_nombre = None
        titulo_solicitud = None

        if solicitud:
            titulo_solicitud = solicitud.titulo

            if solicitud.cliente:
                nombre_cliente = f"{solicitud.cliente.nombres or ''} {solicitud.cliente.apellidos or ''}".strip()
                cliente_nombre = nombre_cliente or solicitud.cliente.username or solicitud.cliente.email

            if solicitud.taller:
                taller_nombre = solicitud.taller.nombre

        if usuario:
            nombre_usuario = f"{usuario.nombres or ''} {usuario.apellidos or ''}".strip()
            usuario_nombre = nombre_usuario or usuario.username or usuario.email

        items.append(
            HistorialSolicitudAdminItem(
                id=item.id,
                solicitud_id=item.solicitud_id,
                usuario_id=item.usuario_id,
                estado_anterior=item.estado_anterior,
                estado_nuevo=item.estado_nuevo,
                accion=item.accion,
                observacion=item.observacion,
                fecha=item.fecha,
                cliente_nombre=cliente_nombre,
                taller_nombre=taller_nombre,
                usuario_nombre=usuario_nombre,
                titulo_solicitud=titulo_solicitud,
            )
        )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id if usuario_actual else None,
        accion="listar",
        modulo="admin_trazabilidad",
        descripcion="Se consultó el listado administrativo de trazabilidad de incidentes",
        metodo_http="GET",
        ruta="/admin/trazabilidad",
        estado="exito",
    )
    db.commit()

    return HistorialSolicitudAdminListResponse(
        total=total,
        page=page,
        size=size,
        pages=pages,
        items=items,
    )


def obtener_trazabilidad_por_solicitud_admin(
    db: Session,
    solicitud_id: int,
    usuario_actual: Optional[Usuario] = None,
) -> SolicitudTrazabilidadDetalleResponse:
    solicitud = (
        db.query(SolicitudEmergencia)
        .options(
            joinedload(SolicitudEmergencia.cliente),
            joinedload(SolicitudEmergencia.taller),
            joinedload(SolicitudEmergencia.historial).joinedload(HistorialSolicitud.usuario),
        )
        .filter(SolicitudEmergencia.id == solicitud_id)
        .first()
    )

    if not solicitud:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Solicitud no encontrada",
        )

    cliente_nombre = None
    if solicitud.cliente:
        nombre_cliente = f"{solicitud.cliente.nombres or ''} {solicitud.cliente.apellidos or ''}".strip()
        cliente_nombre = nombre_cliente or solicitud.cliente.username or solicitud.cliente.email

    taller_nombre = solicitud.taller.nombre if solicitud.taller else None

    historial_ordenado = sorted(solicitud.historial, key=lambda h: h.fecha)

    historial = []
    for item in historial_ordenado:
        usuario_nombre = None
        if item.usuario:
            nombre_usuario = f"{item.usuario.nombres or ''} {item.usuario.apellidos or ''}".strip()
            usuario_nombre = nombre_usuario or item.usuario.username or item.usuario.email

        historial.append(
            HistorialSolicitudDetalleResponse(
                id=item.id,
                solicitud_id=item.solicitud_id,
                usuario_id=item.usuario_id,
                estado_anterior=item.estado_anterior,
                estado_nuevo=item.estado_nuevo,
                accion=item.accion,
                observacion=item.observacion,
                fecha=item.fecha,
                usuario_nombre=usuario_nombre,
            )
        )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id if usuario_actual else None,
        accion="ver_detalle",
        modulo="admin_trazabilidad",
        descripcion=f"Se consultó la trazabilidad completa de la solicitud ID {solicitud_id}",
        metodo_http="GET",
        ruta=f"/admin/trazabilidad/solicitud/{solicitud_id}",
        estado="exito",
    )
    db.commit()

    return SolicitudTrazabilidadDetalleResponse(
        solicitud_id=solicitud.id,
        titulo_solicitud=solicitud.titulo,
        cliente_nombre=cliente_nombre,
        taller_nombre=taller_nombre,
        historial=historial,
    )