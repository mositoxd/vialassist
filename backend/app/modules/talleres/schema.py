from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel, Field, ConfigDict

from app.modules.usuarios.schema import UsuarioResponse
from app.modules.especialidades_taller.schema import EspecialidadTallerResponse


class TallerBase(BaseModel):
    nombre: str = Field(..., min_length=3, max_length=150)
    descripcion: Optional[str] = Field(default=None, max_length=1000)
    direccion_taller: Optional[str] = Field(default=None, max_length=255)

    latitud: Optional[float] = None
    longitud: Optional[float] = None

    radio_cobertura_km: int = Field(default=10, ge=1, le=200)
    capacidad_atencion: int = Field(default=1, ge=1, le=100)


class TallerCreate(TallerBase):
    usuario_id: int


class TallerResponse(TallerBase):
    model_config = ConfigDict(from_attributes=True)

    id: int
    usuario_id: int
    disponible: bool
    activo: bool
    estado_aprobacion: str
    comision_pct: int
    fecha_registro: Optional[datetime] = None
    especialidades: List[EspecialidadTallerResponse] = []


class TallerUpdate(BaseModel):
    nombre: Optional[str] = Field(default=None, min_length=3, max_length=150)
    descripcion: Optional[str] = Field(default=None, max_length=1000)
    direccion_taller: Optional[str] = Field(default=None, max_length=255)

    latitud: Optional[float] = None
    longitud: Optional[float] = None

    radio_cobertura_km: Optional[int] = Field(default=None, ge=1, le=200)
    capacidad_atencion: Optional[int] = Field(default=None, ge=1, le=100)

    disponible: Optional[bool] = None
    especialidades_ids: Optional[List[int]] = None


class RegisterTallerResponse(BaseModel):
    message: str
    usuario: UsuarioResponse
    taller: TallerResponse


class TallerProfileResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    nombre: str
    descripcion: Optional[str] = None
    direccion_taller: Optional[str] = None

    latitud: Optional[float] = None
    longitud: Optional[float] = None

    radio_cobertura_km: int
    capacidad_atencion: int

    disponible: bool
    activo: bool
    estado_aprobacion: str
    comision_pct: int
    fecha_registro: Optional[datetime] = None

    usuario: UsuarioResponse
    especialidades: List[EspecialidadTallerResponse] = []


# =========================
# 🛡️ ADMIN - RESPUESTAS
# =========================
class TallerAdminListItemResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    usuario_id: int

    nombre: str
    descripcion: Optional[str] = None
    direccion_taller: Optional[str] = None

    latitud: Optional[float] = None
    longitud: Optional[float] = None

    radio_cobertura_km: int
    capacidad_atencion: int

    disponible: bool
    activo: bool
    estado_aprobacion: str
    comision_pct: int
    fecha_registro: Optional[datetime] = None

    usuario: UsuarioResponse
    especialidades: List[EspecialidadTallerResponse] = []


class TallerAdminDetailResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    usuario_id: int

    nombre: str
    descripcion: Optional[str] = None
    direccion_taller: Optional[str] = None

    latitud: Optional[float] = None
    longitud: Optional[float] = None

    radio_cobertura_km: int
    capacidad_atencion: int

    disponible: bool
    activo: bool
    estado_aprobacion: str
    comision_pct: int
    fecha_registro: Optional[datetime] = None

    usuario: UsuarioResponse
    especialidades: List[EspecialidadTallerResponse] = []


class TallerAdminListResponse(BaseModel):
    items: List[TallerAdminListItemResponse]
    total: int
    page: int
    size: int
    pages: int


# =========================
# 🛡️ ADMIN - REQUESTS
# =========================
class TallerAdminUpdateRequest(BaseModel):
    nombre: Optional[str] = Field(default=None, min_length=3, max_length=150)
    descripcion: Optional[str] = Field(default=None, max_length=1000)
    direccion_taller: Optional[str] = Field(default=None, max_length=255)

    latitud: Optional[float] = None
    longitud: Optional[float] = None

    radio_cobertura_km: Optional[int] = Field(default=None, ge=1, le=200)
    capacidad_atencion: Optional[int] = Field(default=None, ge=1, le=100)
    disponible: Optional[bool] = None


class TallerCambiarEstadoRequest(BaseModel):
    activo: bool


class TallerActualizarComisionRequest(BaseModel):
    comision_pct: int = Field(..., ge=0, le=100)


class TallerAdminRechazarRequest(BaseModel):
    motivo: Optional[str] = Field(default=None, max_length=500)