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
# 💰 TRANSACCIONES / PAGOS
# =========================
class PagoTransaccionOut(BaseModel):
    id: int
    cobro_id: int
    solicitud_id: int
    metodo_pago_id: Optional[int] = None

    tipo: str
    monto: float
    moneda: str
    estado: str

    proveedor: Optional[str] = None
    referencia_externa: Optional[str] = None
    mensaje_respuesta: Optional[str] = None
    confirmada: bool = False

    fecha_confirmacion: Optional[datetime] = None

    # Datos del cobro
    total_cobro: float
    comision_plataforma: float
    monto_taller: float
    estado_pago: str
    metodo_pago: Optional[str] = None
    comprobante_url: Optional[str] = None

    # Datos de la solicitud
    titulo_solicitud: Optional[str] = None
    estado_solicitud: Optional[str] = None
    fecha_reporte: Optional[datetime] = None


class PagoResumenOut(BaseModel):
    cantidad_transacciones: int
    total_pagado: float = 0
    total_comision_plataforma: float = 0
    total_taller: float = 0
    moneda: str = "BOB"
