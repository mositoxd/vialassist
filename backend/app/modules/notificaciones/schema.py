from datetime import datetime
from typing import Optional

from pydantic import BaseModel, ConfigDict


class NotificacionResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    usuario_id: int
    solicitud_id: Optional[int] = None

    titulo: str
    mensaje: str
    tipo: Optional[str] = None
    canal: Optional[str] = None
    data_json: Optional[str] = None

    leida: bool
    enviada: bool

    fecha_envio: Optional[datetime] = None
    fecha_lectura: Optional[datetime] = None


class NotificacionesListResponse(BaseModel):
    total: int
    no_leidas: int
    items: list[NotificacionResponse]
