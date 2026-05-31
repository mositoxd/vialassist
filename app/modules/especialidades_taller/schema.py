from datetime import datetime
from typing import Optional, List

from pydantic import BaseModel, ConfigDict


class EspecialidadTallerBase(BaseModel):
    nombre: str
    descripcion: Optional[str] = None
    activo: bool = True


class EspecialidadTallerCreate(EspecialidadTallerBase):
    pass


class EspecialidadTallerUpdate(BaseModel):
    nombre: Optional[str] = None
    descripcion: Optional[str] = None
    activo: Optional[bool] = None


class EspecialidadTallerResponse(EspecialidadTallerBase):
    id: int
    fecha_registro: datetime

    model_config = ConfigDict(from_attributes=True)


class EspecialidadTallerListResponse(BaseModel):
    total: int
    page: int
    size: int
    items: List[EspecialidadTallerResponse]