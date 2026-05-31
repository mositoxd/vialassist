from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.auth.dependencies import get_current_user
from app.modules.usuarios.model import Usuario

from app.modules.reportes.service_dashboard_admin import obtener_dashboard_data

router = APIRouter(
    prefix="/admin/dashboard",
    tags=["Admin - Dashboard"],
)

@router.get("")
def obtener_dashboard(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_dashboard_data(db)