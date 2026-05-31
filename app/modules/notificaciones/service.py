from datetime import datetime
from typing import Optional

from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from app.modules.usuarios.model import Notificacion, Usuario
from app.modules.notificaciones.schema import NotificacionesListResponse


def listar_notificaciones_usuario(
    db: Session,
    usuario_id: int,
    solo_no_leidas: bool = False,
    page: int = 1,
    size: int = 20,
) -> NotificacionesListResponse:
    usuario = db.query(Usuario).filter(Usuario.id == usuario_id).first()

    if not usuario:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado",
        )

    query = db.query(Notificacion).filter(
        Notificacion.usuario_id == usuario_id,
        Notificacion.enviada == True,
    )

    if solo_no_leidas:
        query = query.filter(Notificacion.leida == False)

    total = query.count()

    no_leidas = (
        db.query(Notificacion)
        .filter(
            Notificacion.usuario_id == usuario_id,
            Notificacion.enviada == True,
            Notificacion.leida == False,
        )
        .count()
    )

    items = (
        query.order_by(Notificacion.fecha_envio.desc())
        .offset((page - 1) * size)
        .limit(size)
        .all()
    )

    return NotificacionesListResponse(
        total=total,
        no_leidas=no_leidas,
        items=items,
    )


def marcar_notificacion_como_leida(
    db: Session,
    notificacion_id: int,
    usuario_id: int,
):
    notificacion = (
        db.query(Notificacion)
        .filter(
            Notificacion.id == notificacion_id,
            Notificacion.usuario_id == usuario_id,
        )
        .first()
    )

    if not notificacion:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notificación no encontrada",
        )

    notificacion.leida = True
    notificacion.fecha_lectura = datetime.utcnow()

    db.commit()
    db.refresh(notificacion)

    return notificacion
