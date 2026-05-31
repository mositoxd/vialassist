from datetime import datetime
from typing import Optional

from pydantic import BaseModel, ConfigDict, EmailStr, Field, model_validator

from app.modules.usuarios.schema import UsuarioResponse


class EspecialidadEmbeddedResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    nombre: str
    descripcion: Optional[str] = None
    activo: bool


class TecnicoBase(BaseModel):
    especialidad_id: Optional[int] = None
    observaciones: Optional[str] = None
    disponible: Optional[bool] = True
    activo: Optional[bool] = True


class TecnicoCreateRequest(BaseModel):
    usuario_id: int
    especialidad_id: Optional[int] = None
    observaciones: Optional[str] = None
    disponible: Optional[bool] = True
    activo: Optional[bool] = True


class TecnicoRegistroCompletoRequest(BaseModel):
    username: str = Field(..., min_length=3, max_length=100)
    email: EmailStr
    password: str = Field(..., min_length=6, max_length=72)
    confirm_password: str = Field(..., min_length=6, max_length=72)

    nombres: str = Field(..., min_length=1, max_length=100)
    apellidos: str = Field(..., min_length=1, max_length=100)
    celular: Optional[str] = Field(default=None, max_length=30)
    ci: Optional[str] = Field(default=None, max_length=30)
    direccion: Optional[str] = Field(default=None, max_length=255)

    especialidad_id: Optional[int] = None
    observaciones: Optional[str] = None
    disponible: Optional[bool] = True
    activo: Optional[bool] = True

    @model_validator(mode="after")
    def validar_passwords(self):
        if self.password != self.confirm_password:
            raise ValueError("La contraseña y su confirmación no coinciden")
        return self


class TecnicoUpdateRequest(BaseModel):
    especialidad_id: Optional[int] = None
    observaciones: Optional[str] = None
    disponible: Optional[bool] = None
    activo: Optional[bool] = None


class TecnicoDisponibilidadUpdateRequest(BaseModel):
    disponible: bool


class TecnicoUbicacionUpdateRequest(BaseModel):
    latitud_actual: float
    longitud_actual: float


class TecnicoResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    usuario_id: int
    taller_id: int

    codigo_tecnico: Optional[str] = None
    especialidad_id: Optional[int] = None
    observaciones: Optional[str] = None

    disponible: bool
    activo: bool

    latitud_actual: Optional[float] = None
    longitud_actual: Optional[float] = None
    fecha_ultima_ubicacion: Optional[datetime] = None

    fecha_registro: Optional[datetime] = None
    fecha_actualizacion: Optional[datetime] = None


class TecnicoDetalleResponse(TecnicoResponse):
    usuario: Optional[UsuarioResponse] = None
    especialidad: Optional[EspecialidadEmbeddedResponse] = None


class TecnicoResumenResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    usuario_id: int
    taller_id: int
    codigo_tecnico: Optional[str] = None
    especialidad_id: Optional[int] = None
    disponible: bool
    activo: bool
    especialidad: Optional[EspecialidadEmbeddedResponse] = None


class TecnicoUsuarioResponse(BaseModel):
    tecnico: TecnicoDetalleResponse
    usuario: UsuarioResponse


class MessageResponse(BaseModel):
    message: str