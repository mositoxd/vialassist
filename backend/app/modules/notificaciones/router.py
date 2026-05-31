from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.auth.dependencies import get_current_user
from app.modules.usuarios.model import Usuario
from app.modules.notificaciones.schema import (
    NotificacionResponse,
    NotificacionesListResponse,
)
from app.modules.notificaciones.service import (
    listar_notificaciones_usuario,
    marcar_notificacion_como_leida,
)

router = APIRouter(
    prefix="/notificaciones",
    tags=["Notificaciones"],
)


@router.get(
    "/mis-notificaciones",
    response_model=NotificacionesListResponse,
)
def obtener_mis_notificaciones(
    solo_no_leidas: bool = Query(False),
    page: int = Query(1, ge=1),
    size: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_notificaciones_usuario(
        db=db,
        usuario_id=current_user.id,
        solo_no_leidas=solo_no_leidas,
        page=page,
        size=size,
    )


@router.get(
    "/usuario/{usuario_id}",
    response_model=NotificacionesListResponse,
)
def obtener_notificaciones_por_usuario(
    usuario_id: int,
    solo_no_leidas: bool = Query(False),
    page: int = Query(1, ge=1),
    size: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_notificaciones_usuario(
        db=db,
        usuario_id=usuario_id,
        solo_no_leidas=solo_no_leidas,
        page=page,
        size=size,
    )


@router.patch(
    "/{notificacion_id}/leer",
    response_model=NotificacionResponse,
)
def marcar_como_leida(
    notificacion_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return marcar_notificacion_como_leida(
        db=db,
        notificacion_id=notificacion_id,
        usuario_id=current_user.id,
    )
