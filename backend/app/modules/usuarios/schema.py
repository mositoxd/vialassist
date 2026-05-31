from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel, EmailStr, Field, ConfigDict, model_validator


# =========================
# 🛡️ ROL
# =========================
class RolResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    nombre: str
    descripcion: Optional[str] = None
    activo: bool


# =========================
# 🔗 USUARIO - ROL
# =========================
class UsuarioRolResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    fecha_asignacion: Optional[datetime] = None
    rol: RolResponse


# =========================
# 👤 USUARIO
# =========================
class UsuarioResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    username: str
    email: EmailStr
    nombres: Optional[str] = None
    apellidos: Optional[str] = None
    celular: Optional[str] = None
    ci: Optional[str] = None
    direccion: Optional[str] = None
    foto_perfil: Optional[str] = None
    activo: bool
    email_verificado: bool
    requiere_cambio_password: bool = False
    fecha_registro: Optional[datetime] = None
    roles: list[UsuarioRolResponse] = []

# =========================
# 📜 BITÁCORA
# =========================
class BitacoraUsuarioResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    username: str
    email: EmailStr
    nombres: Optional[str] = None
    apellidos: Optional[str] = None


class BitacoraResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    usuario_id: int
    usuario: Optional[BitacoraUsuarioResponse] = None

    accion: Optional[str] = None
    modulo: Optional[str] = None
    descripcion: Optional[str] = None
    metodo_http: Optional[str] = None
    ruta: Optional[str] = None
    ip: Optional[str] = None
    estado: Optional[str] = None
    fecha: Optional[datetime] = None


class BitacoraListResponse(BaseModel):
    items: List[BitacoraResponse]
    total: int
    page: int
    size: int
    pages: int

# =========================
# ✏️ ACTUALIZAR USUARIO
# =========================
class UsuarioUpdate(BaseModel):
    nombres: Optional[str] = Field(default=None, max_length=100)
    apellidos: Optional[str] = Field(default=None, max_length=100)
    celular: Optional[str] = Field(default=None, max_length=30)
    ci: Optional[str] = Field(default=None, max_length=30)
    direccion: Optional[str] = Field(default=None, max_length=255)


# =========================
# 🔐 CAMBIAR CONTRASEÑA
# =========================
class CambiarPasswordRequest(BaseModel):
    password_actual: str = Field(..., min_length=6, max_length=128)
    password_nueva: str = Field(..., min_length=6, max_length=128)
    password_nueva_confirmacion: str = Field(..., min_length=6, max_length=128)

    @model_validator(mode="after")
    def validar_passwords(self):
        if self.password_nueva != self.password_nueva_confirmacion:
            raise ValueError("La nueva contraseña y su confirmación no coinciden")

        if self.password_actual == self.password_nueva:
            raise ValueError("La nueva contraseña no puede ser igual a la actual")

        return self


# =========================
# 📝 RESPUESTAS GENERALES
# =========================
class RegisterResponse(BaseModel):
    message: str
    usuario: UsuarioResponse


class VerifyEmailRequest(BaseModel):
    email: EmailStr
    codigo: str = Field(..., min_length=6, max_length=6)


class ResendCodeRequest(BaseModel):
    email: EmailStr


class CheckAvailabilityRequest(BaseModel):
    email: Optional[EmailStr] = None
    username: Optional[str] = Field(default=None, min_length=3, max_length=50)


class CheckAvailabilityResponse(BaseModel):
    email_available: bool
    username_available: bool
    username_suggestions: list[str] = []


class LoginRequest(BaseModel):
    identifier: str = Field(..., min_length=3, max_length=150)
    password: str = Field(..., min_length=1)
    push_token: Optional[str] = None
    plataforma: Optional[str] = Field(default="mobile", max_length=20)
    proveedor: Optional[str] = Field(default="fcm", max_length=20)
    user_agent: Optional[str] = Field(default=None, max_length=255)


class LogoutRequest(BaseModel):
    push_token: Optional[str] = None


class RefreshTokenRequest(BaseModel):
    refresh_token: str


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    usuario: UsuarioResponse
    requiere_cambio_password: bool = False


class MessageResponse(BaseModel):
    message: str


class UsuarioAdminCreate(BaseModel):
    username: str = Field(..., min_length=3, max_length=100)
    email: EmailStr
    password: str = Field(..., min_length=6, max_length=128)

    nombres: Optional[str] = Field(default=None, max_length=100)
    apellidos: Optional[str] = Field(default=None, max_length=100)
    celular: Optional[str] = Field(default=None, max_length=30)
    ci: Optional[str] = Field(default=None, max_length=30)
    direccion: Optional[str] = Field(default=None, max_length=255)
    foto_perfil: Optional[str] = Field(default=None, max_length=500)

    activo: bool = True
    email_verificado: bool = False
    requiere_cambio_password: bool = True

    roles_ids: List[int] = []


class UsuarioAdminUpdate(BaseModel):
    username: Optional[str] = Field(default=None, min_length=3, max_length=100)
    email: Optional[EmailStr] = None

    nombres: Optional[str] = Field(default=None, max_length=100)
    apellidos: Optional[str] = Field(default=None, max_length=100)
    celular: Optional[str] = Field(default=None, max_length=30)
    ci: Optional[str] = Field(default=None, max_length=30)
    direccion: Optional[str] = Field(default=None, max_length=255)
    foto_perfil: Optional[str] = Field(default=None, max_length=500)

    activo: Optional[bool] = None
    email_verificado: Optional[bool] = None
    requiere_cambio_password: Optional[bool] = None

    roles_ids: Optional[List[int]] = None


class UsuarioListResponse(BaseModel):
    items: List[UsuarioResponse]
    total: int
    page: int
    size: int
    pages: int


class CambiarEstadoUsuarioRequest(BaseModel):
    activo: bool


class RolListItemResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    nombre: str
    descripcion: Optional[str] = None
    activo: bool


class RolListResponse(BaseModel):
    items: List[RolListItemResponse]