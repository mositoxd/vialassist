from typing import List, Optional

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.auth.dependencies import get_current_user
from app.modules.usuarios.model import Usuario
from app.modules.pagos.schema_admin import (
    MetodoPagoCreate,
    MetodoPagoOut,
    MetodoPagoUpdate,
    PagoTransaccionOut,
    PagoHistorialOut,
    PagoComprobanteOut,
)
from app.modules.pagos.service_admin import (
    crear_metodo_pago,
    listar_metodos_pago,
    obtener_metodo_pago_por_id,
    actualizar_metodo_pago,
    eliminar_metodo_pago,
    desactivar_metodo_pago,
    listar_pagos_transacciones,
    obtener_pago_transaccion_por_id,
    listar_pagos_historial,
    obtener_pago_historial_por_id,
    listar_pagos_comprobantes,
    obtener_pago_comprobante_por_id,
)

router = APIRouter(
    prefix="/pagos",
    tags=["Admin - Pagos"],
)


# =========================================================
# 💳 MÉTODOS DE PAGO
# =========================================================
@router.get(
    "/metodos-pago/disponibles",
    response_model=List[MetodoPagoOut],
    status_code=status.HTTP_200_OK,
    summary="Listar métodos de pago disponibles",
)
def listar_metodos_disponibles_route(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_metodos_pago(
        db=db,
        solo_activos=True,
        usuario_id_actor=current_user.id,
    )


@router.get(
    "/metodos-pago",
    response_model=List[MetodoPagoOut],
    status_code=status.HTTP_200_OK,
    summary="Listar métodos de pago",
)
def listar_todos_los_metodos_route(
    solo_activos: bool = Query(False),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_metodos_pago(
        db=db,
        solo_activos=solo_activos,
        usuario_id_actor=current_user.id,
    )


@router.get(
    "/metodos-pago/{metodo_id}",
    response_model=MetodoPagoOut,
    status_code=status.HTTP_200_OK,
    summary="Obtener detalle de método de pago",
)
def obtener_metodo_route(
    metodo_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_metodo_pago_por_id(
        db=db,
        metodo_id=metodo_id,
        usuario_id_actor=current_user.id,
    )


@router.post(
    "/metodos-pago",
    response_model=MetodoPagoOut,
    status_code=status.HTTP_201_CREATED,
    summary="Crear método de pago",
)
def crear_metodo_route(
    payload: MetodoPagoCreate,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return crear_metodo_pago(
        db=db,
        payload=payload,
        usuario_id_actor=current_user.id,
    )


@router.put(
    "/metodos-pago/{metodo_id}",
    response_model=MetodoPagoOut,
    status_code=status.HTTP_200_OK,
    summary="Actualizar método de pago",
)
def actualizar_metodo_route(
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


@router.patch(
    "/metodos-pago/{metodo_id}/desactivar",
    response_model=MetodoPagoOut,
    status_code=status.HTTP_200_OK,
    summary="Desactivar método de pago",
)
def desactivar_metodo_route(
    metodo_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return desactivar_metodo_pago(
        db=db,
        metodo_id=metodo_id,
        usuario_id_actor=current_user.id,
    )


@router.delete(
    "/metodos-pago/{metodo_id}",
    status_code=status.HTTP_200_OK,
    summary="Eliminar método de pago",
)
def eliminar_metodo_route(
    metodo_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return eliminar_metodo_pago(
        db=db,
        metodo_id=metodo_id,
        usuario_id_actor=current_user.id,
    )


# =========================================================
# 💸 TRANSACCIONES DE PAGO
# =========================================================
@router.get(
    "/transacciones",
    response_model=List[PagoTransaccionOut],
    status_code=status.HTTP_200_OK,
    summary="Listar transacciones de pago",
)
def listar_transacciones_route(
    estado: Optional[str] = Query(None),
    metodo_pago_id: Optional[int] = Query(None),
    usuario_id: Optional[int] = Query(None),
    cobro_id: Optional[int] = Query(None),
    solo_confirmadas: Optional[bool] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_pagos_transacciones(
        db=db,
        estado=estado,
        metodo_pago_id=metodo_pago_id,
        usuario_id=usuario_id,
        cobro_id=cobro_id,
        solo_confirmadas=solo_confirmadas,
        usuario_id_actor=current_user.id,
    )


@router.get(
    "/transacciones/{transaccion_id}",
    response_model=PagoTransaccionOut,
    status_code=status.HTTP_200_OK,
    summary="Obtener detalle de transacción",
)
def obtener_transaccion_route(
    transaccion_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_pago_transaccion_por_id(
        db=db,
        transaccion_id=transaccion_id,
        usuario_id_actor=current_user.id,
    )


# =========================================================
# 🕓 HISTORIAL DE PAGOS
# =========================================================
@router.get(
    "/historial",
    response_model=List[PagoHistorialOut],
    status_code=status.HTTP_200_OK,
    summary="Listar historial de pagos",
)
def listar_historial_route(
    cobro_id: Optional[int] = Query(None),
    usuario_id: Optional[int] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_pagos_historial(
        db=db,
        cobro_id=cobro_id,
        usuario_id=usuario_id,
        usuario_id_actor=current_user.id,
    )


@router.get(
    "/historial/{historial_id}",
    response_model=PagoHistorialOut,
    status_code=status.HTTP_200_OK,
    summary="Obtener detalle de historial de pago",
)
def obtener_historial_route(
    historial_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_pago_historial_por_id(
        db=db,
        historial_id=historial_id,
        usuario_id_actor=current_user.id,
    )


# =========================================================
# 🧾 COMPROBANTES DE PAGO
# =========================================================
@router.get(
    "/comprobantes",
    response_model=List[PagoComprobanteOut],
    status_code=status.HTTP_200_OK,
    summary="Listar comprobantes de pago",
)
def listar_comprobantes_route(
    tipo: Optional[str] = Query(None),
    usuario_id: Optional[int] = Query(None),
    cobro_id: Optional[int] = Query(None),
    solo_activos: Optional[bool] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_pagos_comprobantes(
        db=db,
        tipo=tipo,
        usuario_id=usuario_id,
        cobro_id=cobro_id,
        solo_activos=solo_activos,
        usuario_id_actor=current_user.id,
    )


@router.get(
    "/comprobantes/{comprobante_id}",
    response_model=PagoComprobanteOut,
    status_code=status.HTTP_200_OK,
    summary="Obtener detalle de comprobante",
)
def obtener_comprobante_route(
    comprobante_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_pago_comprobante_por_id(
        db=db,
        comprobante_id=comprobante_id,
        usuario_id_actor=current_user.id,
    )