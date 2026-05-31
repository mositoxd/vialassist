from typing import Optional

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.usuarios.model import Usuario
from app.modules.usuarios.schema import (
    UsuarioResponse,
    UsuarioAdminCreate,
    UsuarioAdminUpdate,
    UsuarioListResponse,
    CambiarEstadoUsuarioRequest,
    MessageResponse,
    RolListResponse,
)
from app.modules.usuarios.service_admin import (
    listar_usuarios,
    obtener_usuario_por_id,
    crear_usuario,
    actualizar_usuario,
    cambiar_estado_usuario,
    eliminar_usuario_logico,
    listar_roles_activos,
)

# ⚠️ CAMBIA ESTE IMPORT por tu dependencia real de usuario autenticado
from app.modules.auth.dependencies import get_current_user

router = APIRouter(
    prefix="/admin/usuarios",
    tags=["Admin - Usuarios"],
)


@router.get(
    "",
    response_model=UsuarioListResponse,
    status_code=status.HTTP_200_OK,
    summary="Listar usuarios",
)
def listar_usuarios_route(
    page: int = Query(1, ge=1),
    size: int = Query(10, ge=1, le=100),
    search: Optional[str] = Query(None),
    activo: Optional[bool] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_usuarios(
        db=db,
        page=page,
        size=size,
        search=search,
        activo=activo,
        admin_usuario_id=current_user.id,
    )


@router.get(
    "/roles",
    response_model=RolListResponse,
    status_code=status.HTTP_200_OK,
    summary="Listar roles activos",
)
def listar_roles_route(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_roles_activos(
        db=db,
        admin_usuario_id=current_user.id,
    )


@router.get(
    "/{usuario_id}",
    response_model=UsuarioResponse,
    status_code=status.HTTP_200_OK,
    summary="Obtener detalle de usuario",
)
def obtener_usuario_por_id_route(
    usuario_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_usuario_por_id(
        db=db,
        usuario_id=usuario_id,
        admin_usuario_id=current_user.id,
    )


@router.post(
    "",
    response_model=UsuarioResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Crear usuario",
)
def crear_usuario_route(
    payload: UsuarioAdminCreate,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return crear_usuario(
        db=db,
        payload=payload,
        admin_usuario_id=current_user.id,
    )


@router.patch(
    "/{usuario_id}",
    response_model=UsuarioResponse,
    status_code=status.HTTP_200_OK,
    summary="Actualizar usuario",
)
def actualizar_usuario_route(
    usuario_id: int,
    payload: UsuarioAdminUpdate,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return actualizar_usuario(
        db=db,
        usuario_id=usuario_id,
        payload=payload,
        admin_usuario_id=current_user.id,
    )


@router.patch(
    "/{usuario_id}/estado",
    response_model=UsuarioResponse,
    status_code=status.HTTP_200_OK,
    summary="Cambiar estado del usuario",
)
def cambiar_estado_usuario_route(
    usuario_id: int,
    payload: CambiarEstadoUsuarioRequest,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return cambiar_estado_usuario(
        db=db,
        usuario_id=usuario_id,
        activo=payload.activo,
        admin_usuario_id=current_user.id,
    )


@router.delete(
    "/{usuario_id}",
    response_model=MessageResponse,
    status_code=status.HTTP_200_OK,
    summary="Eliminación lógica de usuario",
)
def eliminar_usuario_logico_route(
    usuario_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return eliminar_usuario_logico(
        db=db,
        usuario_id=usuario_id,
        admin_usuario_id=current_user.id,
    )