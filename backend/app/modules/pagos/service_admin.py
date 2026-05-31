from typing import Optional

from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from app.utils.bitacora import registrar_bitacora
from app.modules.pagos.model import (
    MetodoPago,
    PagoTransaccion,
    PagoHistorial,
    PagoComprobante,
)
from app.modules.pagos.schema_admin import (
    MetodoPagoCreate,
    MetodoPagoUpdate,
)


# =========================
# 💳 MÉTODOS DE PAGO
# =========================
def crear_metodo_pago(
    db: Session,
    payload: MetodoPagoCreate,
    usuario_id_actor: Optional[int] = None,
) -> MetodoPago:
    codigo_normalizado = payload.codigo.strip().lower()
    nombre_normalizado = payload.nombre.strip()

    existente_codigo = (
        db.query(MetodoPago)
        .filter(MetodoPago.codigo == codigo_normalizado)
        .first()
    )
    if existente_codigo:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Ya existe un método de pago con ese código.",
        )

    existente_nombre = (
        db.query(MetodoPago)
        .filter(MetodoPago.nombre == nombre_normalizado)
        .first()
    )
    if existente_nombre:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Ya existe un método de pago con ese nombre.",
        )

    try:
        metodo = MetodoPago(
            nombre=nombre_normalizado,
            codigo=codigo_normalizado,
            descripcion=payload.descripcion.strip() if payload.descripcion else None,
            proveedor=payload.proveedor.strip().lower() if payload.proveedor else None,
            requiere_pasarela=payload.requiere_pasarela,
            activo=payload.activo,
        )

        db.add(metodo)
        db.flush()

        registrar_bitacora(
            db=db,
            usuario_id=usuario_id_actor,
            accion="crear",
            modulo="pagos_metodos",
            descripcion=f"Se creó el método de pago '{metodo.nombre}' con código '{metodo.codigo}'",
            metodo_http="POST",
            ruta="/pagos/metodos-pago",
            estado="exito",
        )

        db.commit()
        db.refresh(metodo)
        return metodo

    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error creando método de pago: {str(e)}",
        )


def listar_metodos_pago(
    db: Session,
    solo_activos: bool = False,
    usuario_id_actor: Optional[int] = None,
):
    query = db.query(MetodoPago)

    if solo_activos:
        query = query.filter(MetodoPago.activo == True)

    items = query.order_by(MetodoPago.id.asc()).all()

    registrar_bitacora(
        db=db,
        usuario_id=usuario_id_actor,
        accion="listar",
        modulo="pagos_metodos",
        descripcion="Se consultó el listado de métodos de pago",
        metodo_http="GET",
        ruta="/pagos/metodos-pago",
        estado="exito",
    )

    db.commit()
    return items


def obtener_metodo_pago_por_id(
    db: Session,
    metodo_id: int,
    usuario_id_actor: Optional[int] = None,
) -> MetodoPago:
    metodo = db.query(MetodoPago).filter(MetodoPago.id == metodo_id).first()

    if not metodo:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Método de pago no encontrado.",
        )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_id_actor,
        accion="ver_detalle",
        modulo="pagos_metodos",
        descripcion=f"Se consultó el detalle del método de pago ID {metodo_id}",
        metodo_http="GET",
        ruta=f"/pagos/metodos-pago/{metodo_id}",
        estado="exito",
    )

    db.commit()
    return metodo


def actualizar_metodo_pago(
    db: Session,
    metodo_id: int,
    payload: MetodoPagoUpdate,
    usuario_id_actor: Optional[int] = None,
) -> MetodoPago:
    metodo = db.query(MetodoPago).filter(MetodoPago.id == metodo_id).first()

    if not metodo:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Método de pago no encontrado.",
        )

    try:
        nombre_anterior = metodo.nombre
        codigo_anterior = metodo.codigo

        if payload.codigo is not None:
            nuevo_codigo = payload.codigo.strip().lower()
            existente_codigo = (
                db.query(MetodoPago)
                .filter(
                    MetodoPago.codigo == nuevo_codigo,
                    MetodoPago.id != metodo_id,
                )
                .first()
            )
            if existente_codigo:
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="Ya existe otro método de pago con ese código.",
                )
            metodo.codigo = nuevo_codigo

        if payload.nombre is not None:
            nuevo_nombre = payload.nombre.strip()
            existente_nombre = (
                db.query(MetodoPago)
                .filter(
                    MetodoPago.nombre == nuevo_nombre,
                    MetodoPago.id != metodo_id,
                )
                .first()
            )
            if existente_nombre:
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="Ya existe otro método de pago con ese nombre.",
                )
            metodo.nombre = nuevo_nombre

        if payload.descripcion is not None:
            metodo.descripcion = payload.descripcion.strip() if payload.descripcion else None

        if payload.proveedor is not None:
            metodo.proveedor = payload.proveedor.strip().lower() if payload.proveedor else None

        if payload.requiere_pasarela is not None:
            metodo.requiere_pasarela = payload.requiere_pasarela

        if payload.activo is not None:
            metodo.activo = payload.activo

        registrar_bitacora(
            db=db,
            usuario_id=usuario_id_actor,
            accion="actualizar",
            modulo="pagos_metodos",
            descripcion=(
                f"Se actualizó el método de pago ID {metodo.id}. "
                f"Antes: {nombre_anterior} ({codigo_anterior}). "
                f"Ahora: {metodo.nombre} ({metodo.codigo})"
            ),
            metodo_http="PUT",
            ruta=f"/pagos/metodos-pago/{metodo.id}",
            estado="exito",
        )

        db.commit()
        db.refresh(metodo)
        return metodo

    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error actualizando método de pago: {str(e)}",
        )


def eliminar_metodo_pago(
    db: Session,
    metodo_id: int,
    usuario_id_actor: Optional[int] = None,
):
    metodo = db.query(MetodoPago).filter(MetodoPago.id == metodo_id).first()

    if not metodo:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Método de pago no encontrado.",
        )

    try:
        nombre = metodo.nombre
        codigo = metodo.codigo

        db.delete(metodo)

        registrar_bitacora(
            db=db,
            usuario_id=usuario_id_actor,
            accion="eliminar",
            modulo="pagos_metodos",
            descripcion=f"Se eliminó el método de pago '{nombre}' con código '{codigo}'",
            metodo_http="DELETE",
            ruta=f"/pagos/metodos-pago/{metodo_id}",
            estado="exito",
        )

        db.commit()
        return {"detail": "Método de pago eliminado correctamente."}

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error eliminando método de pago: {str(e)}",
        )


def desactivar_metodo_pago(
    db: Session,
    metodo_id: int,
    usuario_id_actor: Optional[int] = None,
) -> MetodoPago:
    metodo = db.query(MetodoPago).filter(MetodoPago.id == metodo_id).first()

    if not metodo:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Método de pago no encontrado.",
        )

    try:
        metodo.activo = False

        registrar_bitacora(
            db=db,
            usuario_id=usuario_id_actor,
            accion="desactivar",
            modulo="pagos_metodos",
            descripcion=f"Se desactivó el método de pago '{metodo.nombre}' con ID {metodo.id}",
            metodo_http="PATCH",
            ruta=f"/pagos/metodos-pago/{metodo.id}/desactivar",
            estado="exito",
        )

        db.commit()
        db.refresh(metodo)
        return metodo

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error desactivando método de pago: {str(e)}",
        )


# =========================
# 💸 TRANSACCIONES
# =========================
def listar_pagos_transacciones(
    db: Session,
    estado: str | None = None,
    metodo_pago_id: int | None = None,
    usuario_id: int | None = None,
    cobro_id: int | None = None,
    solo_confirmadas: bool | None = None,
    usuario_id_actor: Optional[int] = None,
):
    query = db.query(PagoTransaccion)

    if estado:
        query = query.filter(PagoTransaccion.estado == estado.strip().lower())

    if metodo_pago_id is not None:
        query = query.filter(PagoTransaccion.metodo_pago_id == metodo_pago_id)

    if usuario_id is not None:
        query = query.filter(PagoTransaccion.usuario_id == usuario_id)

    if cobro_id is not None:
        query = query.filter(PagoTransaccion.cobro_id == cobro_id)

    if solo_confirmadas is not None:
        query = query.filter(PagoTransaccion.confirmada == solo_confirmadas)

    items = query.order_by(PagoTransaccion.fecha_creacion.desc()).all()

    registrar_bitacora(
        db=db,
        usuario_id=usuario_id_actor,
        accion="listar",
        modulo="pagos_transacciones",
        descripcion="Se consultó el listado de transacciones de pago",
        metodo_http="GET",
        ruta="/pagos/transacciones",
        estado="exito",
    )

    db.commit()
    return items


def obtener_pago_transaccion_por_id(
    db: Session,
    transaccion_id: int,
    usuario_id_actor: Optional[int] = None,
) -> PagoTransaccion:
    transaccion = (
        db.query(PagoTransaccion)
        .filter(PagoTransaccion.id == transaccion_id)
        .first()
    )

    if not transaccion:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Transacción de pago no encontrada.",
        )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_id_actor,
        accion="ver_detalle",
        modulo="pagos_transacciones",
        descripcion=f"Se consultó el detalle de la transacción de pago ID {transaccion_id}",
        metodo_http="GET",
        ruta=f"/pagos/transacciones/{transaccion_id}",
        estado="exito",
    )

    db.commit()
    return transaccion


# =========================
# 🕓 HISTORIAL DE PAGOS
# =========================
def listar_pagos_historial(
    db: Session,
    cobro_id: int | None = None,
    usuario_id: int | None = None,
    usuario_id_actor: Optional[int] = None,
):
    query = db.query(PagoHistorial)

    if cobro_id is not None:
        query = query.filter(PagoHistorial.cobro_id == cobro_id)

    if usuario_id is not None:
        query = query.filter(PagoHistorial.usuario_id == usuario_id)

    items = query.order_by(PagoHistorial.fecha.desc()).all()

    registrar_bitacora(
        db=db,
        usuario_id=usuario_id_actor,
        accion="listar",
        modulo="pagos_historial",
        descripcion="Se consultó el historial de pagos",
        metodo_http="GET",
        ruta="/pagos/historial",
        estado="exito",
    )

    db.commit()
    return items


def obtener_pago_historial_por_id(
    db: Session,
    historial_id: int,
    usuario_id_actor: Optional[int] = None,
) -> PagoHistorial:
    historial = db.query(PagoHistorial).filter(PagoHistorial.id == historial_id).first()

    if not historial:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Registro de historial de pago no encontrado.",
        )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_id_actor,
        accion="ver_detalle",
        modulo="pagos_historial",
        descripcion=f"Se consultó el detalle del historial de pago ID {historial_id}",
        metodo_http="GET",
        ruta=f"/pagos/historial/{historial_id}",
        estado="exito",
    )

    db.commit()
    return historial


# =========================
# 🧾 COMPROBANTES DE PAGO
# =========================
def listar_pagos_comprobantes(
    db: Session,
    tipo: str | None = None,
    usuario_id: int | None = None,
    cobro_id: int | None = None,
    solo_activos: bool | None = None,
    usuario_id_actor: Optional[int] = None,
):
    query = db.query(PagoComprobante)

    if tipo:
        query = query.filter(PagoComprobante.tipo == tipo.strip().lower())

    if usuario_id is not None:
        query = query.filter(PagoComprobante.usuario_id == usuario_id)

    if cobro_id is not None:
        query = query.filter(PagoComprobante.cobro_id == cobro_id)

    if solo_activos is not None:
        query = query.filter(PagoComprobante.activo == solo_activos)

    items = query.order_by(PagoComprobante.fecha_subida.desc()).all()

    registrar_bitacora(
        db=db,
        usuario_id=usuario_id_actor,
        accion="listar",
        modulo="pagos_comprobantes",
        descripcion="Se consultó el listado de comprobantes de pago",
        metodo_http="GET",
        ruta="/pagos/comprobantes",
        estado="exito",
    )

    db.commit()
    return items


def obtener_pago_comprobante_por_id(
    db: Session,
    comprobante_id: int,
    usuario_id_actor: Optional[int] = None,
) -> PagoComprobante:
    comprobante = (
        db.query(PagoComprobante)
        .filter(PagoComprobante.id == comprobante_id)
        .first()
    )

    if not comprobante:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Comprobante de pago no encontrado.",
        )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_id_actor,
        accion="ver_detalle",
        modulo="pagos_comprobantes",
        descripcion=f"Se consultó el detalle del comprobante de pago ID {comprobante_id}",
        metodo_http="GET",
        ruta=f"/pagos/comprobantes/{comprobante_id}",
        estado="exito",
    )

    db.commit()
    return comprobante