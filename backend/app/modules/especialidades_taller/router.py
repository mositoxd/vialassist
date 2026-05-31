from typing import Optional

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.especialidades_taller import service
from app.modules.especialidades_taller.schema import (
    EspecialidadTallerCreate,
    EspecialidadTallerUpdate,
    EspecialidadTallerResponse,
    EspecialidadTallerListResponse,
)

router = APIRouter(
    prefix="/especialidades-taller",
    tags=["Especialidades Taller"],
)


@router.get("/", response_model=EspecialidadTallerListResponse)
def listar_especialidades_route(
    page: int = Query(1, ge=1),
    size: int = Query(10, ge=1, le=100),
    search: Optional[str] = Query(default=None),
    activo: Optional[bool] = Query(default=None),
    db: Session = Depends(get_db),
):
    return service.listar_especialidades(
        db=db,
        page=page,
        size=size,
        search=search,
        activo=activo,
    )


@router.get("/activas", response_model=list[EspecialidadTallerResponse])
def listar_especialidades_activas_route(
    db: Session = Depends(get_db),
):
    result = service.listar_especialidades(
        db=db,
        page=1,
        size=100,
        activo=True,
    )
    return result["items"]


@router.get("/{especialidad_id}", response_model=EspecialidadTallerResponse)
def obtener_especialidad_route(
    especialidad_id: int,
    db: Session = Depends(get_db),
):
    especialidad = service.obtener_especialidad(db, especialidad_id)

    if not especialidad:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Especialidad no encontrada",
        )

    return especialidad


@router.post(
    "/",
    response_model=EspecialidadTallerResponse,
    status_code=status.HTTP_201_CREATED,
)
def crear_especialidad_route(
    data: EspecialidadTallerCreate,
    db: Session = Depends(get_db),
):
    especialidad = service.crear_especialidad(db, data)

    if not especialidad:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Ya existe una especialidad con ese nombre",
        )

    return especialidad


@router.put("/{especialidad_id}", response_model=EspecialidadTallerResponse)
def actualizar_especialidad_route(
    especialidad_id: int,
    data: EspecialidadTallerUpdate,
    db: Session = Depends(get_db),
):
    especialidad = service.actualizar_especialidad(
        db=db,
        especialidad_id=especialidad_id,
        data=data,
    )

    if not especialidad:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Especialidad no encontrada",
        )

    return especialidad


@router.delete("/{especialidad_id}", response_model=EspecialidadTallerResponse)
def eliminar_especialidad_route(
    especialidad_id: int,
    db: Session = Depends(get_db),
):
    especialidad = service.eliminar_especialidad(db, especialidad_id)

    if not especialidad:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Especialidad no encontrada",
        )

    return especialidad