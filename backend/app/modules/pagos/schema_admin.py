from datetime import datetime
from typing import Optional

from pydantic import BaseModel, ConfigDict


# =========================
# 💳 MÉTODO DE PAGO
# =========================
class MetodoPagoBase(BaseModel):
    nombre: str
    codigo: str
    descripcion: Optional[str] = None
    proveedor: Optional[str] = None
    requiere_pasarela: bool = False
    activo: bool = True


class MetodoPagoCreate(MetodoPagoBase):
    pass


class MetodoPagoUpdate(BaseModel):
    nombre: Optional[str] = None
    codigo: Optional[str] = None
    descripcion: Optional[str] = None
    proveedor: Optional[str] = None
    requiere_pasarela: Optional[bool] = None
    activo: Optional[bool] = None


class MetodoPagoOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    nombre: str
    codigo: str
    descripcion: Optional[str] = None
    proveedor: Optional[str] = None
    requiere_pasarela: bool
    activo: bool
    fecha_creacion: datetime
    fecha_actualizacion: datetime


# =========================
# 💸 TRANSACCIÓN DE PAGO
# =========================
class PagoTransaccionOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    cobro_id: int
    metodo_pago_id: Optional[int] = None
    usuario_id: Optional[int] = None
    proveedor: Optional[str] = None
    tipo: str
    monto: float
    moneda: str
    estado: str
    payment_intent_id: Optional[str] = None
    charge_id: Optional[str] = None
    checkout_session_id: Optional[str] = None
    referencia_externa: Optional[str] = None
    codigo_respuesta: Optional[str] = None
    mensaje_respuesta: Optional[str] = None
    request_payload: Optional[str] = None
    response_payload: Optional[str] = None
    confirmada: bool
    fecha_confirmacion: Optional[datetime] = None
    fecha_creacion: datetime
    fecha_actualizacion: datetime


# =========================
# 🕓 HISTORIAL DE PAGO
# =========================
class PagoHistorialOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    cobro_id: int
    usuario_id: Optional[int] = None
    estado_anterior: Optional[str] = None
    estado_nuevo: str
    accion: Optional[str] = None
    observacion: Optional[str] = None
    referencia_externa: Optional[str] = None
    fecha: datetime


# =========================
# 🧾 COMPROBANTE DE PAGO
# =========================
class PagoComprobanteOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    cobro_id: int
    usuario_id: Optional[int] = None
    tipo: str
    url_archivo: str
    public_id: Optional[str] = None
    nombre_archivo: Optional[str] = None
    mime_type: Optional[str] = None
    descripcion: Optional[str] = None
    activo: bool
    fecha_subida: datetime
    fecha_actualizacion: datetime