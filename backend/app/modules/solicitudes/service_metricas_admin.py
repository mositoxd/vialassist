from typing import Optional
from sqlalchemy.orm import Session

from app.modules.solicitudes.model import SolicitudEmergencia, SolicitudMetrica
from app.modules.solicitudes.schema import (
    AdminActividadRecienteItem,
    AdminMetricasResponse,
    AdminResumenEstadosResponse,
    AdminResumenPrioridadesResponse,
)
from app.utils.bitacora import registrar_bitacora


def obtener_metricas_admin(
    db: Session,
    usuario_actual=None,  # 🔥 nuevo
) -> AdminMetricasResponse:

    solicitudes = db.query(SolicitudEmergencia).all()
    metricas = db.query(SolicitudMetrica).all()

    total_incidentes = len(solicitudes)

    activos = sum(
        1 for s in solicitudes
        if (s.estado or "").lower() not in ["finalizado", "cancelado", "rechazada", "cerrada"]
    )

    cerrados = sum(
        1 for s in solicitudes
        if (s.estado or "").lower() in ["finalizado", "cancelado", "rechazada", "cerrada"]
    )

    pendientes = sum(1 for s in solicitudes if (s.estado or "").lower() == "pendiente")
    en_revision = sum(1 for s in solicitudes if (s.estado or "").lower() == "en_revision")
    aceptadas = sum(1 for s in solicitudes if (s.estado or "").lower() == "aceptada")
    rechazadas = sum(1 for s in solicitudes if (s.estado or "").lower() == "rechazada")
    en_proceso = sum(1 for s in solicitudes if (s.estado or "").lower() == "en_proceso")
    atendidos = sum(1 for s in solicitudes if (s.estado or "").lower() == "atendido")
    finalizados = sum(1 for s in solicitudes if (s.estado or "").lower() == "finalizado")
    cancelados = sum(1 for s in solicitudes if (s.estado or "").lower() == "cancelado")

    alta = sum(1 for s in solicitudes if (s.prioridad or "").lower() == "alta")
    media = sum(1 for s in solicitudes if (s.prioridad or "").lower() == "media")
    baja = sum(1 for s in solicitudes if (s.prioridad or "").lower() == "baja")
    sin_prioridad = sum(
        1 for s in solicitudes
        if not s.prioridad or (s.prioridad or "").strip() == ""
    )

    tiempos_atencion = [
        m.tiempo_total_atencion_seg
        for m in metricas
        if m.tiempo_total_atencion_seg is not None
    ]

    tiempo_promedio_atencion_seg = (
        sum(tiempos_atencion) / len(tiempos_atencion)
        if tiempos_atencion else None
    )

    tiempos_asignacion = [
        m.tiempo_hasta_asignacion_seg
        for m in metricas
        if m.tiempo_hasta_asignacion_seg is not None
    ]

    tiempo_promedio_asignacion_seg = (
        sum(tiempos_asignacion) / len(tiempos_asignacion)
        if tiempos_asignacion else None
    )

    recientes = sorted(
        solicitudes,
        key=lambda s: s.fecha_reporte,
        reverse=True,
    )[:10]

    actividad_reciente = [
        AdminActividadRecienteItem(
            solicitud_id=s.id,
            titulo=s.titulo,
            estado=s.estado,
            prioridad=s.prioridad,
            fecha_reporte=s.fecha_reporte,
        )
        for s in recientes
    ]

    # 🔥 BITÁCORA
    registrar_bitacora(
        db=db,
        usuario_id=usuario_actual.id if usuario_actual else None,
        accion="listar",
        modulo="admin_metricas",
        descripcion="Se consultaron las métricas generales del sistema",
        metodo_http="GET",
        ruta="/admin/metricas",
        estado="exito",
    )
    db.commit()

    return AdminMetricasResponse(
        total_incidentes=total_incidentes,
        activos=activos,
        cerrados=cerrados,
        tiempo_promedio_atencion_seg=tiempo_promedio_atencion_seg,
        tiempo_promedio_asignacion_seg=tiempo_promedio_asignacion_seg,
        estados=AdminResumenEstadosResponse(
            pendientes=pendientes,
            en_revision=en_revision,
            aceptadas=aceptadas,
            rechazadas=rechazadas,
            en_proceso=en_proceso,
            atendidos=atendidos,
            finalizados=finalizados,
            cancelados=cancelados,
        ),
        prioridades=AdminResumenPrioridadesResponse(
            alta=alta,
            media=media,
            baja=baja,
            sin_prioridad=sin_prioridad,
        ),
        actividad_reciente=actividad_reciente,
    )