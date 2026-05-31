from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from app.modules.usuarios.model import Usuario
from app.modules.usuarios.schema import (
    UsuarioResponse,
    UsuarioUpdate,
    CambiarPasswordRequest,
    MessageResponse,
)
from app.modules.auth.security import verify_password, hash_password


def obtener_mi_usuario(
    db: Session,
    current_user: Usuario,
) -> UsuarioResponse:
    usuario = db.query(Usuario).filter(Usuario.id == current_user.id).first()

    if not usuario:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado",
        )

    return usuario


def actualizar_mi_usuario(
    db: Session,
    current_user: Usuario,
    payload: UsuarioUpdate,
) -> UsuarioResponse:
    usuario = db.query(Usuario).filter(Usuario.id == current_user.id).first()

    if not usuario:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado",
        )

    data = payload.model_dump(exclude_unset=True)

    campos_bloqueados = {
        "id",
        "username",
        "email",
        "foto_perfil",
        "activo",
        "email_verificado",
        "fecha_registro",
        "roles",
        "password",
        "password_hash",
        "requiere_cambio_password",
    }

    for field in campos_bloqueados:
        data.pop(field, None)

    for field in ["nombres", "apellidos", "celular", "ci", "direccion"]:
        if field in data and data[field] is not None:
            data[field] = data[field].strip()

    for field, value in data.items():
        setattr(usuario, field, value)

    try:
        db.commit()
        db.refresh(usuario)
        return usuario

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error actualizando usuario: {str(e)}",
        )


def cambiar_mi_password(
    db: Session,
    current_user: Usuario,
    payload: CambiarPasswordRequest,
) -> MessageResponse:
    usuario = db.query(Usuario).filter(Usuario.id == current_user.id).first()

    if not usuario:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Usuario no encontrado",
        )

    if not verify_password(payload.password_actual, usuario.password_hash):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="La contraseña actual es incorrecta",
        )

    usuario.password_hash = hash_password(payload.password_nueva)

    # 🔥 Ya cambió su contraseña, entonces se libera la obligación
    usuario.requiere_cambio_password = False

    try:
        db.commit()
        return MessageResponse(message="Contraseña actualizada correctamente")

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error actualizando contraseña: {str(e)}",
        )