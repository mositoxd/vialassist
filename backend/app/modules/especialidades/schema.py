from datetime import datetime
from typing import Optional

from pydantic import BaseModel, ConfigDict


class EspecialidadResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    nombre: str
    descripcion: Optional[str] = None
    activo: Optional[bool] = True
    fecha_registro: Optional[datetime] = None
    fecha_actualizacion: Optional[datetime] = None