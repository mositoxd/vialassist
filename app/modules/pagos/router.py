from typing import List

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.auth.dependencies import get_current_user
from app.modules.usuarios.model import Usuario

from app.modules.pagos.schema import (
    MetodoPagoCreate,
    MetodoPagoOut,
    MetodoPagoUpdate,
    PagoTransaccionOut,
    PagoResumenOut,
)

from app.modules.pagos.service import (
    crear_metodo_pago,
    listar_metodos_pago,
    obtener_metodo_pago_por_id,
    actualizar_metodo_pago,
    eliminar_metodo_pago,
    desactivar_metodo_pago,
    listar_mis_transacciones_cliente,
    listar_mis_transacciones_taller,
    obtener_resumen_pagos_cliente,
    obtener_resumen_pagos_taller,
)

router = APIRouter(prefix="/metodos-pago", tags=["Métodos de Pago"])


# =========================
# CLIENTE / GENERAL
# =========================
@router.get("/disponibles", response_model=List[MetodoPagoOut])
def listar_metodos_disponibles(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_metodos_pago(
        db=db,
        solo_activos=True,
        usuario_id_actor=current_user.id,
    )


# =========================
# CLIENTE - TRANSACCIONES
# IMPORTANTE: van antes de /{metodo_id}
# =========================
@router.get("/mis-transacciones", response_model=List[PagoTransaccionOut])
def mis_transacciones_cliente(
    tipo: str | None = Query(None),
    estado: str | None = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_mis_transacciones_cliente(
        db=db,
        usuario_actual=current_user,
        tipo=tipo,
        estado=estado,
    )


@router.get("/mi-resumen", response_model=PagoResumenOut)
def mi_resumen_pagos_cliente(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_resumen_pagos_cliente(
        db=db,
        usuario_actual=current_user,
    )


# =========================
# TALLER - TRANSACCIONES
# IMPORTANTE: van antes de /{metodo_id}
# =========================
@router.get("/taller/mis-transacciones", response_model=List[PagoTransaccionOut])
def mis_transacciones_taller(
    tipo: str | None = Query(None),
    estado: str | None = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_mis_transacciones_taller(
        db=db,
        usuario_actual=current_user,
        tipo=tipo,
        estado=estado,
    )


@router.get("/taller/mi-resumen", response_model=PagoResumenOut)
def mi_resumen_pagos_taller(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_resumen_pagos_taller(
        db=db,
        usuario_actual=current_user,
    )


# =========================
# ADMIN
# =========================
@router.get("/", response_model=List[MetodoPagoOut])
def listar_todos_los_metodos(
    solo_activos: bool = Query(False),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_metodos_pago(
        db=db,
        solo_activos=solo_activos,
        usuario_id_actor=current_user.id,
    )


@router.post("/", response_model=MetodoPagoOut, status_code=201)
def crear_metodo(
    payload: MetodoPagoCreate,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return crear_metodo_pago(
        db=db,
        payload=payload,
        usuario_id_actor=current_user.id,
    )


# =========================
# ADMIN POR ID
# IMPORTANTE: estas rutas dinámicas van al final
# =========================
@router.get("/{metodo_id}", response_model=MetodoPagoOut)
def obtener_metodo(
    metodo_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_metodo_pago_por_id(
        db=db,
        metodo_id=metodo_id,
        usuario_id_actor=current_user.id,
    )


@router.put("/{metodo_id}", response_model=MetodoPagoOut)
def actualizar_metodo(
    metodo_id: int,
    payload: MetodoPagoUpdate,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return actualizar_metodo_pago(
        db=db,
        metodo_id=metodo_id,
        payload=payload,
        usuario_id_actor=current_user.id,
    )


@router.patch("/{metodo_id}/desactivar", response_model=MetodoPagoOut)
def desactivar_metodo(
    metodo_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return desactivar_metodo_pago(
        db=db,
        metodo_id=metodo_id,
        usuario_id_actor=current_user.id,
    )


@router.delete("/{metodo_id}")
def eliminar_metodo(
    metodo_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return eliminar_metodo_pago(
        db=db,
        metodo_id=metodo_id,
        usuario_id_actor=current_user.id,
    )
