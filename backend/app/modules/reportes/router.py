from datetime import datetime
from typing import Optional

from fastapi import APIRouter, Depends, Query
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.auth.dependencies import get_current_user
from app.modules.usuarios.model import Usuario
from app.modules.reportes.service import (
    generar_reporte_bitacora_excel,
    generar_reporte_bitacora_pdf,
    generar_reporte_pagos_excel,
    generar_reporte_pagos_pdf,
    generar_reporte_solicitudes_excel,
    generar_reporte_solicitudes_pdf,
    generar_reporte_vehiculos_excel,
    generar_reporte_vehiculos_pdf,
)

router = APIRouter(
    prefix="/admin/reportes",
    tags=["Admin - Reportes"],
)


@router.get("/bitacora/excel")
def descargar_reporte_bitacora_excel(
    fecha_inicio: Optional[datetime] = Query(None),
    fecha_fin: Optional[datetime] = Query(None),
    usuario_id: Optional[int] = Query(None),
    modulo: Optional[str] = Query(None),
    accion: Optional[str] = Query(None),
    estado: Optional[str] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    archivo = generar_reporte_bitacora_excel(
        db=db,
        fecha_inicio=fecha_inicio,
        fecha_fin=fecha_fin,
        usuario_id=usuario_id,
        modulo=modulo,
        accion=accion,
        estado=estado,
    )

    return StreamingResponse(
        archivo,
        media_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        headers={"Content-Disposition": "attachment; filename=reporte_bitacora.xlsx"},
    )


@router.get("/bitacora/pdf")
def descargar_reporte_bitacora_pdf(
    fecha_inicio: Optional[datetime] = Query(None),
    fecha_fin: Optional[datetime] = Query(None),
    usuario_id: Optional[int] = Query(None),
    modulo: Optional[str] = Query(None),
    accion: Optional[str] = Query(None),
    estado: Optional[str] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    archivo = generar_reporte_bitacora_pdf(
        db=db,
        fecha_inicio=fecha_inicio,
        fecha_fin=fecha_fin,
        usuario_id=usuario_id,
        modulo=modulo,
        accion=accion,
        estado=estado,
    )

    return StreamingResponse(
        archivo,
        media_type="application/pdf",
        headers={"Content-Disposition": "attachment; filename=reporte_bitacora.pdf"},
    )


@router.get("/pagos/excel")
def descargar_reporte_pagos_excel(
    fecha_inicio: Optional[datetime] = Query(None),
    fecha_fin: Optional[datetime] = Query(None),
    estado: Optional[str] = Query(None),
    metodo_pago_id: Optional[int] = Query(None),
    usuario_id: Optional[int] = Query(None),
    confirmada: Optional[bool] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    archivo = generar_reporte_pagos_excel(
        db=db,
        fecha_inicio=fecha_inicio,
        fecha_fin=fecha_fin,
        estado=estado,
        metodo_pago_id=metodo_pago_id,
        usuario_id=usuario_id,
        confirmada=confirmada,
    )

    return StreamingResponse(
        archivo,
        media_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        headers={"Content-Disposition": "attachment; filename=reporte_pagos.xlsx"},
    )


@router.get("/pagos/pdf")
def descargar_reporte_pagos_pdf(
    fecha_inicio: Optional[datetime] = Query(None),
    fecha_fin: Optional[datetime] = Query(None),
    estado: Optional[str] = Query(None),
    metodo_pago_id: Optional[int] = Query(None),
    usuario_id: Optional[int] = Query(None),
    confirmada: Optional[bool] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    archivo = generar_reporte_pagos_pdf(
        db=db,
        fecha_inicio=fecha_inicio,
        fecha_fin=fecha_fin,
        estado=estado,
        metodo_pago_id=metodo_pago_id,
        usuario_id=usuario_id,
        confirmada=confirmada,
    )

    return StreamingResponse(
        archivo,
        media_type="application/pdf",
        headers={"Content-Disposition": "attachment; filename=reporte_pagos.pdf"},
    )


@router.get("/solicitudes/excel")
def descargar_reporte_solicitudes_excel(
    fecha_inicio: Optional[datetime] = Query(None),
    fecha_fin: Optional[datetime] = Query(None),
    estado: Optional[str] = Query(None),
    estado_asignacion: Optional[str] = Query(None),
    prioridad: Optional[str] = Query(None),
    activo: Optional[bool] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    archivo = generar_reporte_solicitudes_excel(
        db=db,
        fecha_inicio=fecha_inicio,
        fecha_fin=fecha_fin,
        estado=estado,
        estado_asignacion=estado_asignacion,
        prioridad=prioridad,
        activo=activo,
    )

    return StreamingResponse(
        archivo,
        media_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        headers={"Content-Disposition": "attachment; filename=reporte_solicitudes.xlsx"},
    )


@router.get("/solicitudes/pdf")
def descargar_reporte_solicitudes_pdf(
    fecha_inicio: Optional[datetime] = Query(None),
    fecha_fin: Optional[datetime] = Query(None),
    estado: Optional[str] = Query(None),
    estado_asignacion: Optional[str] = Query(None),
    prioridad: Optional[str] = Query(None),
    activo: Optional[bool] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    archivo = generar_reporte_solicitudes_pdf(
        db=db,
        fecha_inicio=fecha_inicio,
        fecha_fin=fecha_fin,
        estado=estado,
        estado_asignacion=estado_asignacion,
        prioridad=prioridad,
        activo=activo,
    )

    return StreamingResponse(
        archivo,
        media_type="application/pdf",
        headers={"Content-Disposition": "attachment; filename=reporte_solicitudes.pdf"},
    )


@router.get("/vehiculos/excel")
def descargar_reporte_vehiculos_excel(
    activo: Optional[bool] = Query(None),
    tipo_vehiculo_id: Optional[int] = Query(None),
    usuario_id: Optional[int] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    archivo = generar_reporte_vehiculos_excel(
        db=db,
        activo=activo,
        tipo_vehiculo_id=tipo_vehiculo_id,
        usuario_id=usuario_id,
    )

    return StreamingResponse(
        archivo,
        media_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        headers={"Content-Disposition": "attachment; filename=reporte_vehiculos.xlsx"},
    )


@router.get("/vehiculos/pdf")
def descargar_reporte_vehiculos_pdf(
    activo: Optional[bool] = Query(None),
    tipo_vehiculo_id: Optional[int] = Query(None),
    usuario_id: Optional[int] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    archivo = generar_reporte_vehiculos_pdf(
        db=db,
        activo=activo,
        tipo_vehiculo_id=tipo_vehiculo_id,
        usuario_id=usuario_id,
    )

    return StreamingResponse(
        archivo,
        media_type="application/pdf",
        headers={"Content-Disposition": "attachment; filename=reporte_vehiculos.pdf"},
    )