from typing import Optional

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.auth.dependencies import get_current_user
from app.modules.usuarios.model import Usuario
from app.modules.solicitudes.schema import (
    SolicitudAdminListResponse,
    SolicitudResponse,
    SolicitudUpdateEstado,
)
from app.modules.solicitudes.service_admin import (
    listar_solicitudes_admin,
    obtener_solicitud_admin_por_id,
    actualizar_estado_solicitud_admin,
)

router = APIRouter(
    prefix="/admin/solicitudes",
    tags=["Admin - Solicitudes"],
)


@router.get(
    "",
    response_model=SolicitudAdminListResponse,
    status_code=status.HTTP_200_OK,
    summary="Listar solicitudes para administración",
)
def listar_solicitudes_admin_route(
    page: int = Query(1, ge=1),
    size: int = Query(10, ge=1, le=100),
    search: Optional[str] = Query(None),
    estado: Optional[str] = Query(None),
    estado_asignacion: Optional[str] = Query(None),
    prioridad: Optional[str] = Query(None),
    activo: Optional[bool] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_solicitudes_admin(
        db=db,
        page=page,
        size=size,
        search=search,
        estado=estado,
        estado_asignacion=estado_asignacion,
        prioridad=prioridad,
        activo=activo,
        usuario_actual=current_user,
    )


@router.get(
    "/{solicitud_id}",
    response_model=SolicitudResponse,
    status_code=status.HTTP_200_OK,
    summary="Obtener detalle de una solicitud para administración",
)
def obtener_solicitud_admin_por_id_route(
    solicitud_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_solicitud_admin_por_id(
        db=db,
        solicitud_id=solicitud_id,
        usuario_actual=current_user,
    )


@router.patch(
    "/{solicitud_id}/estado",
    response_model=SolicitudResponse,
    status_code=status.HTTP_200_OK,
    summary="Actualizar estado de una solicitud desde administración",
)
async def actualizar_estado_solicitud_admin_route(
    solicitud_id: int,
    payload: SolicitudUpdateEstado,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return await actualizar_estado_solicitud_admin(
        db=db,
        solicitud_id=solicitud_id,
        payload=payload,
        usuario_actual=current_user,
    )