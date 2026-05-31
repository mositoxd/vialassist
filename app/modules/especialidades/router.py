from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.especialidades.schema import EspecialidadResponse
from app.modules.especialidades.service import listar_especialidades
from app.modules.usuarios.model import Usuario
from app.modules.auth.dependencies import get_current_user

router = APIRouter(prefix="/especialidades", tags=["Especialidades"])


@router.get("/", response_model=list[EspecialidadResponse])
def get_especialidades(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_especialidades(
        db=db,
        usuario_id=current_user.id,
    )