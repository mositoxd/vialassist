from typing import Optional

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.auth.dependencies import get_current_user
from app.modules.usuarios.model import Usuario
from app.modules.solicitudes.schema import (
    HistorialSolicitudAdminListResponse,
    SolicitudTrazabilidadDetalleResponse,
)
from app.modules.solicitudes.service_trazabilidad_admin import (
    listar_trazabilidad_admin,
    obtener_trazabilidad_por_solicitud_admin,
)

router = APIRouter(
    prefix="/admin/trazabilidad",
    tags=["Admin - Trazabilidad"],
)


@router.get(
    "",
    response_model=HistorialSolicitudAdminListResponse,
    status_code=status.HTTP_200_OK,
    summary="Listar trazabilidad de incidentes para administración",
)
def listar_trazabilidad_admin_route(
    page: int = Query(1, ge=1),
    size: int = Query(10, ge=1, le=100),
    search: Optional[str] = Query(None),
    solicitud_id: Optional[int] = Query(None),
    accion: Optional[str] = Query(None),
    estado_nuevo: Optional[str] = Query(None),
    usuario_id: Optional[int] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_trazabilidad_admin(
        db=db,
        page=page,
        size=size,
        search=search,
        solicitud_id=solicitud_id,
        accion=accion,
        estado_nuevo=estado_nuevo,
        usuario_id=usuario_id,
        usuario_actual=current_user,
    )


@router.get(
    "/solicitud/{solicitud_id}",
    response_model=SolicitudTrazabilidadDetalleResponse,
    status_code=status.HTTP_200_OK,
    summary="Obtener trazabilidad completa de una solicitud",
)
def obtener_trazabilidad_por_solicitud_admin_route(
    solicitud_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_trazabilidad_por_solicitud_admin(
        db=db,
        solicitud_id=solicitud_id,
        usuario_actual=current_user,
    )