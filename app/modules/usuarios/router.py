from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.auth.dependencies import get_current_user
from app.modules.usuarios.model import Usuario
from app.modules.usuarios.schema import (
    UsuarioResponse,
    UsuarioUpdate,
    CambiarPasswordRequest,
    MessageResponse,
)
from app.modules.usuarios.service import (
    obtener_mi_usuario,
    actualizar_mi_usuario,
    cambiar_mi_password,
)

router = APIRouter(prefix="/usuarios", tags=["Usuarios"])


@router.get(
    "/me",
    response_model=UsuarioResponse,
    status_code=status.HTTP_200_OK,
    summary="Obtener datos del usuario autenticado",
)
def obtener_mi_usuario_route(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_mi_usuario(db, current_user)


@router.patch(
    "/me",
    response_model=UsuarioResponse,
    status_code=status.HTTP_200_OK,
    summary="Actualizar datos del usuario autenticado",
)
def actualizar_mi_usuario_route(
    payload: UsuarioUpdate,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return actualizar_mi_usuario(db, current_user, payload)


@router.patch(
    "/me/password",
    response_model=MessageResponse,
    status_code=status.HTTP_200_OK,
    summary="Cambiar contraseña del usuario autenticado",
)
def cambiar_mi_password_route(
    payload: CambiarPasswordRequest,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return cambiar_mi_password(db, current_user, payload)