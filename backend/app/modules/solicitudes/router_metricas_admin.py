from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.auth.dependencies import get_current_user
from app.modules.usuarios.model import Usuario
from app.modules.solicitudes.schema import AdminMetricasResponse
from app.modules.solicitudes.service_metricas_admin import obtener_metricas_admin

router = APIRouter(
    prefix="/admin/metricas",
    tags=["Admin - Métricas"],
)


@router.get(
    "",
    response_model=AdminMetricasResponse,
    status_code=status.HTTP_200_OK,
)
def obtener_metricas_admin_route(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_metricas_admin(
        db=db,
        usuario_actual=current_user,
    )