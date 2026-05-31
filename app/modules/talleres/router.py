from typing import Optional, List

from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile, status
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.auth.dependencies import get_current_user
from app.modules.usuarios.model import Usuario
from app.modules.talleres.schema import (
    RegisterTallerResponse,
    TallerProfileResponse,
    TallerUpdate,
    TallerResponse,
)
from app.modules.talleres.service import (
    registrar_taller,
    obtener_mi_taller,
    actualizar_mi_taller,
    listar_talleres_activos,
)

router = APIRouter(prefix="/talleres", tags=["Talleres"])


@router.post(
    "/registro",
    response_model=RegisterTallerResponse,
    status_code=status.HTTP_201_CREATED,
)
async def registrar_taller_route(
    username: str = Form(...),
    email: str = Form(...),
    password: str = Form(...),
    confirm_password: str = Form(...),
    nombres: Optional[str] = Form(None),
    apellidos: Optional[str] = Form(None),
    celular: Optional[str] = Form(None),
    ci: Optional[str] = Form(None),
    direccion: Optional[str] = Form(None),
    nombre_taller: str = Form(...),
    descripcion_taller: Optional[str] = Form(None),
    direccion_taller: Optional[str] = Form(None),
    latitud: Optional[float] = Form(None),
    longitud: Optional[float] = Form(None),
    radio_cobertura_km: int = Form(10),
    capacidad_atencion: int = Form(1),
    especialidades_ids: Optional[str] = Form(None),
    foto_perfil: UploadFile | None = File(None),
    db: Session = Depends(get_db),
):
    return await registrar_taller(
        db=db,
        username=username,
        email=email,
        password=password,
        confirm_password=confirm_password,
        nombres=nombres,
        apellidos=apellidos,
        celular=celular,
        ci=ci,
        direccion=direccion,
        nombre_taller=nombre_taller,
        descripcion_taller=descripcion_taller,
        direccion_taller=direccion_taller,
        latitud=latitud,
        longitud=longitud,
        radio_cobertura_km=radio_cobertura_km,
        capacidad_atencion=capacidad_atencion,
        especialidades_ids=especialidades_ids,
        foto_perfil=foto_perfil,
    )

@router.get(
    "/activos",
    response_model=List[TallerResponse],
)
def listar_talleres_activos_route(
    db: Session = Depends(get_db),
):
    return listar_talleres_activos(db=db)

@router.get(
    "/mi-perfil",
    response_model=TallerProfileResponse,
)
def obtener_mi_taller_route(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_mi_taller(
        db=db,
        current_user=current_user,
    )


@router.patch(
    "/mi-perfil",
    response_model=TallerProfileResponse,
)
async def actualizar_mi_taller_route(
    nombre: Optional[str] = Form(None),
    descripcion: Optional[str] = Form(None),
    direccion_taller: Optional[str] = Form(None),
    latitud: Optional[float] = Form(None),
    longitud: Optional[float] = Form(None),
    radio_cobertura_km: Optional[int] = Form(None),
    capacidad_atencion: Optional[int] = Form(None),
    disponible: Optional[bool] = Form(None),
    especialidades_ids: Optional[str] = Form(None),
    foto_perfil: UploadFile | None = File(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    ids_especialidades = None

    if especialidades_ids is not None and especialidades_ids.strip():
        try:
            ids_especialidades = [
                int(x.strip())
                for x in especialidades_ids.split(",")
                if x.strip()
            ]
        except ValueError:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Las especialidades enviadas no son válidas",
            )

    payload = TallerUpdate(
        nombre=nombre,
        descripcion=descripcion,
        direccion_taller=direccion_taller,
        latitud=latitud,
        longitud=longitud,
        radio_cobertura_km=radio_cobertura_km,
        capacidad_atencion=capacidad_atencion,
        disponible=disponible,
        especialidades_ids=ids_especialidades,
    )

    return await actualizar_mi_taller(
        db=db,
        current_user=current_user,
        payload=payload,
        foto_perfil=foto_perfil,
    )
