from typing import Optional

from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from app.modules.pagos.model import MetodoPago
from app.modules.pagos.schema import MetodoPagoCreate, MetodoPagoUpdate
from app.utils.bitacora import registrar_bitacora

from typing import Optional, List
from datetime import datetime
from app.modules.pagos.model import MetodoPago, PagoTransaccion
from app.modules.solicitudes.model import SolicitudCobro, SolicitudEmergencia
from app.modules.talleres.model import Taller
from app.modules.usuarios.model import Usuario
from sqlalchemy.orm import Session, joinedload

from app.modules.pagos.model import MetodoPago, PagoTransaccion
from app.modules.solicitudes.model import SolicitudCobro, SolicitudEmergencia
from app.modules.talleres.model import Taller
# =========================
# 💳 MÉTODOS DE PAGO
# =========================
def crear_metodo_pago(
    db: Session,
    payload: MetodoPagoCreate,
    usuario_id_actor: Optional[int] = None,
) -> MetodoPago:
    existente_codigo = (
        db.query(MetodoPago)
        .filter(MetodoPago.codigo == payload.codigo.strip().lower())
        .first()
    )
    if existente_codigo:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Ya existe un método de pago con ese código.",
        )

    existente_nombre = (
        db.query(MetodoPago)
        .filter(MetodoPago.nombre == payload.nombre.strip())
        .first()
    )
    if existente_nombre:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Ya existe un método de pago con ese nombre.",
        )

    try:
        metodo = MetodoPago(
            nombre=payload.nombre.strip(),
            codigo=payload.codigo.strip().lower(),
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
            modulo="metodos_pago",
            descripcion=f"Se creó el método de pago '{metodo.nombre}'",
            metodo_http="POST",
            ruta="/metodos-pago/",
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
        modulo="metodos_pago",
        descripcion="Se consultó el listado de métodos de pago",
        metodo_http="GET",
        ruta="/metodos-pago/",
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
        modulo="metodos_pago",
        descripcion=f"Se consultó el método de pago ID {metodo_id}",
        metodo_http="GET",
        ruta=f"/metodos-pago/{metodo_id}",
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
            modulo="metodos_pago",
            descripcion=f"Se actualizó el método de pago ID {metodo.id}",
            metodo_http="PUT",
            ruta=f"/metodos-pago/{metodo.id}",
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
        db.delete(metodo)

        registrar_bitacora(
            db=db,
            usuario_id=usuario_id_actor,
            accion="eliminar",
            modulo="metodos_pago",
            descripcion=f"Se eliminó el método de pago '{nombre}' ID {metodo_id}",
            metodo_http="DELETE",
            ruta=f"/metodos-pago/{metodo_id}",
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
            modulo="metodos_pago",
            descripcion=f"Se desactivó el método de pago ID {metodo.id}",
            metodo_http="PATCH",
            ruta=f"/metodos-pago/{metodo.id}/desactivar",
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
# 💰 TRANSACCIONES / PAGOS
# =========================
def _get_taller_by_user(db: Session, usuario_actual: Usuario) -> Taller:
    taller = (
        db.query(Taller)
        .filter(Taller.usuario_id == usuario_actual.id)
        .first()
    )

    if not taller:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No se encontró un taller asociado al usuario autenticado.",
        )

    return taller


def _map_transaccion_pago(transaccion: PagoTransaccion) -> dict:
    cobro = transaccion.cobro
    solicitud = cobro.solicitud if cobro else None

    return {
        "id": transaccion.id,
        "cobro_id": transaccion.cobro_id,
        "solicitud_id": cobro.solicitud_id if cobro else None,
        "metodo_pago_id": transaccion.metodo_pago_id,

        "tipo": transaccion.tipo,
        "monto": float(transaccion.monto or 0),
        "moneda": transaccion.moneda or "BOB",
        "estado": transaccion.estado,

        "proveedor": transaccion.proveedor,
        "referencia_externa": transaccion.referencia_externa,
        "mensaje_respuesta": transaccion.mensaje_respuesta,
        "confirmada": bool(transaccion.confirmada),

        "fecha_confirmacion": transaccion.fecha_confirmacion,

        "total_cobro": float(cobro.total or 0) if cobro else 0,
        "comision_plataforma": float(cobro.comision_plataforma or 0) if cobro else 0,
        "monto_taller": float(cobro.monto_taller or 0) if cobro else 0,
        "estado_pago": cobro.estado_pago if cobro else "desconocido",
        "metodo_pago": cobro.metodo_pago if cobro else None,
        "comprobante_url": cobro.comprobante_url if cobro else None,

        "titulo_solicitud": solicitud.titulo if solicitud else None,
        "estado_solicitud": solicitud.estado if solicitud else None,
        "fecha_reporte": solicitud.fecha_reporte if solicitud else None,
    }


def listar_mis_transacciones_cliente(
    db: Session,
    usuario_actual: Usuario,
    tipo: Optional[str] = None,
    estado: Optional[str] = None,
):
    query = (
        db.query(PagoTransaccion)
        .join(SolicitudCobro, SolicitudCobro.id == PagoTransaccion.cobro_id)
        .join(SolicitudEmergencia, SolicitudEmergencia.id == SolicitudCobro.solicitud_id)
        .options(
            joinedload(PagoTransaccion.cobro).joinedload(SolicitudCobro.solicitud)
        )
        .filter(SolicitudEmergencia.cliente_id == usuario_actual.id)
    )

    if tipo:
        query = query.filter(PagoTransaccion.tipo == tipo)

    if estado:
        query = query.filter(PagoTransaccion.estado == estado)

    transacciones = (
        query
        .order_by(PagoTransaccion.fecha_confirmacion.desc().nullslast())
        .all()
    )

    return [_map_transaccion_pago(t) for t in transacciones]


def listar_mis_transacciones_taller(
    db: Session,
    usuario_actual: Usuario,
    tipo: Optional[str] = None,
    estado: Optional[str] = None,
):
    taller = _get_taller_by_user(db, usuario_actual)

    query = (
        db.query(PagoTransaccion)
        .join(SolicitudCobro, SolicitudCobro.id == PagoTransaccion.cobro_id)
        .join(SolicitudEmergencia, SolicitudEmergencia.id == SolicitudCobro.solicitud_id)
        .options(
            joinedload(PagoTransaccion.cobro).joinedload(SolicitudCobro.solicitud)
        )
        .filter(SolicitudEmergencia.taller_id == taller.id)
    )

    # Para el taller normalmente interesa solo su ingreso neto
    if tipo:
        query = query.filter(PagoTransaccion.tipo == tipo)
    else:
        query = query.filter(PagoTransaccion.tipo == "monto_taller")

    if estado:
        query = query.filter(PagoTransaccion.estado == estado)

    transacciones = (
        query
        .order_by(PagoTransaccion.fecha_confirmacion.desc().nullslast())
        .all()
    )

    return [_map_transaccion_pago(t) for t in transacciones]


def obtener_resumen_pagos_cliente(
    db: Session,
    usuario_actual: Usuario,
):
    transacciones = listar_mis_transacciones_cliente(
        db=db,
        usuario_actual=usuario_actual,
        tipo="pago",
        estado="exitoso",
    )

    total_pagado = sum(float(t["monto"] or 0) for t in transacciones)

    return {
        "cantidad_transacciones": len(transacciones),
        "total_pagado": round(total_pagado, 2),
        "total_comision_plataforma": 0,
        "total_taller": 0,
        "moneda": "BOB",
    }


def obtener_resumen_pagos_taller(
    db: Session,
    usuario_actual: Usuario,
):
    transacciones_taller = listar_mis_transacciones_taller(
        db=db,
        usuario_actual=usuario_actual,
        tipo="monto_taller",
        estado="exitoso",
    )

    total_taller = sum(float(t["monto"] or 0) for t in transacciones_taller)

    return {
        "cantidad_transacciones": len(transacciones_taller),
        "total_pagado": 0,
        "total_comision_plataforma": 0,
        "total_taller": round(total_taller, 2),
        "moneda": "BOB",
    }
