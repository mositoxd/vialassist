from typing import Optional

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.usuarios.schema import BitacoraListResponse
from app.modules.usuarios.service_bitacora import listar_bitacora

router = APIRouter(
    prefix="/admin/bitacora",
    tags=["Admin - Bitácora"],
)


@router.get(
    "",
    response_model=BitacoraListResponse,
    status_code=status.HTTP_200_OK,
    summary="Listar bitácora del sistema",
)
def listar_bitacora_route(
    page: int = Query(1, ge=1),
    size: int = Query(10, ge=1, le=100),
    search: Optional[str] = Query(None),
    modulo: Optional[str] = Query(None),
    estado: Optional[str] = Query(None),
    usuario: Optional[str] = Query(None),
    db: Session = Depends(get_db),
):
    return listar_bitacora(
        db=db,
        page=page,
        size=size,
        search=search,
        modulo=modulo,
        estado=estado,
        usuario=usuario,
    )