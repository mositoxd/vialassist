from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.auth.dependencies import get_current_user
from app.modules.usuarios.model import Usuario
from app.modules.tecnicos.schema import (
    TecnicoCreateRequest,
    TecnicoRegistroCompletoRequest,
    TecnicoDetalleResponse,
    TecnicoUsuarioResponse,
    TecnicoUpdateRequest,
    TecnicoDisponibilidadUpdateRequest,
    TecnicoUbicacionUpdateRequest,
    MessageResponse,
)
from app.modules.tecnicos.service import (
    crear_tecnico,
    crear_tecnico_completo,
    listar_tecnicos,
    listar_tecnicos_de_mi_taller,
    listar_tecnicos_por_taller,
    obtener_tecnico_por_id,
    obtener_usuario_de_tecnico,
    obtener_mi_perfil_tecnico,
    actualizar_tecnico,
    eliminar_tecnico,
    actualizar_disponibilidad_tecnico,
    actualizar_mi_ubicacion_tecnico,
)

router = APIRouter(prefix="/tecnicos", tags=["Tecnicos"])


@router.post("/", response_model=TecnicoDetalleResponse)
def post_tecnico(
    payload: TecnicoCreateRequest,
    db: Session = Depends(get_db),
    usuario_actual: Usuario = Depends(get_current_user),
):
    return crear_tecnico(
        db=db,
        usuario_actual=usuario_actual,
        usuario_id=payload.usuario_id,
        especialidad_id=payload.especialidad_id,
        observaciones=payload.observaciones,
        disponible=payload.disponible if payload.disponible is not None else True,
        activo=payload.activo if payload.activo is not None else True,
    )


@router.post("/registro-completo", response_model=TecnicoDetalleResponse)
def post_tecnico_completo(
    payload: TecnicoRegistroCompletoRequest,
    db: Session = Depends(get_db),
    usuario_actual: Usuario = Depends(get_current_user),
):
    return crear_tecnico_completo(
        db=db,
        usuario_actual=usuario_actual,
        username=payload.username,
        email=payload.email,
        password=payload.password,
        nombres=payload.nombres,
        apellidos=payload.apellidos,
        celular=payload.celular,
        ci=payload.ci,
        direccion=payload.direccion,
        especialidad_id=payload.especialidad_id,
        observaciones=payload.observaciones,
        disponible=payload.disponible if payload.disponible is not None else True,
        activo=payload.activo if payload.activo is not None else True,
    )


@router.get("/", response_model=list[TecnicoDetalleResponse])
def get_tecnicos(
    db: Session = Depends(get_db),
    usuario_actual: Usuario = Depends(get_current_user),
):
    return listar_tecnicos(
        db=db,
        usuario_actual=usuario_actual,
    )


@router.get("/mi-taller", response_model=list[TecnicoDetalleResponse])
def get_tecnicos_de_mi_taller(
    db: Session = Depends(get_db),
    usuario_actual: Usuario = Depends(get_current_user),
):
    return listar_tecnicos_de_mi_taller(
        db=db,
        usuario_actual=usuario_actual,
    )


@router.get("/taller/{taller_id}", response_model=list[TecnicoDetalleResponse])
def get_tecnicos_por_taller(
    taller_id: int,
    db: Session = Depends(get_db),
    usuario_actual: Usuario = Depends(get_current_user),
):
    return listar_tecnicos_por_taller(
        db=db,
        taller_id=taller_id,
        usuario_actual=usuario_actual,
    )


@router.get("/me", response_model=TecnicoDetalleResponse)
def get_mi_perfil_tecnico(
    db: Session = Depends(get_db),
    usuario_actual: Usuario = Depends(get_current_user),
):
    return obtener_mi_perfil_tecnico(
        db=db,
        usuario_actual=usuario_actual,
    )


@router.get("/{tecnico_id}", response_model=TecnicoDetalleResponse)
def get_tecnico_by_id(
    tecnico_id: int,
    db: Session = Depends(get_db),
    usuario_actual: Usuario = Depends(get_current_user),
):
    return obtener_tecnico_por_id(
        db=db,
        tecnico_id=tecnico_id,
        usuario_actual=usuario_actual,
    )


@router.get("/{tecnico_id}/usuario", response_model=TecnicoUsuarioResponse)
def get_usuario_de_tecnico(
    tecnico_id: int,
    db: Session = Depends(get_db),
    usuario_actual: Usuario = Depends(get_current_user),
):
    return obtener_usuario_de_tecnico(
        db=db,
        tecnico_id=tecnico_id,
        usuario_actual=usuario_actual,
    )


@router.patch("/{tecnico_id}", response_model=TecnicoDetalleResponse)
def patch_tecnico(
    tecnico_id: int,
    payload: TecnicoUpdateRequest,
    db: Session = Depends(get_db),
    usuario_actual: Usuario = Depends(get_current_user),
):
    return actualizar_tecnico(
        db=db,
        tecnico_id=tecnico_id,
        usuario_actual=usuario_actual,
        especialidad_id=payload.especialidad_id,
        observaciones=payload.observaciones,
        disponible=payload.disponible,
        activo=payload.activo,
    )


@router.delete("/{tecnico_id}", response_model=MessageResponse)
def delete_tecnico(
    tecnico_id: int,
    db: Session = Depends(get_db),
    usuario_actual: Usuario = Depends(get_current_user),
):
    return eliminar_tecnico(
        db=db,
        tecnico_id=tecnico_id,
        usuario_actual=usuario_actual,
    )


@router.patch("/{tecnico_id}/disponibilidad", response_model=TecnicoDetalleResponse)
def patch_disponibilidad_tecnico(
    tecnico_id: int,
    payload: TecnicoDisponibilidadUpdateRequest,
    db: Session = Depends(get_db),
    usuario_actual: Usuario = Depends(get_current_user),
):
    return actualizar_disponibilidad_tecnico(
        db=db,
        tecnico_id=tecnico_id,
        usuario_actual=usuario_actual,
        disponible=payload.disponible,
    )


@router.patch("/me/ubicacion", response_model=TecnicoDetalleResponse)
def patch_mi_ubicacion_tecnico(
    payload: TecnicoUbicacionUpdateRequest,
    db: Session = Depends(get_db),
    usuario_actual: Usuario = Depends(get_current_user),
):
    return actualizar_mi_ubicacion_tecnico(
        db=db,
        usuario_actual=usuario_actual,
        latitud_actual=payload.latitud_actual,
        longitud_actual=payload.longitud_actual,
    )