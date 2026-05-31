from datetime import datetime
from io import BytesIO
from typing import Optional

from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from reportlab.lib.pagesizes import A4, landscape
from reportlab.lib import colors
from reportlab.platypus import SimpleDocTemplate, Table, TableStyle, Paragraph, Spacer
from reportlab.lib.styles import getSampleStyleSheet
from sqlalchemy.orm import Session, joinedload
from app.modules.pagos.model import PagoTransaccion
from app.modules.usuarios.model import Bitacora, Usuario
from app.modules.solicitudes.model import SolicitudEmergencia
from app.modules.vehiculos.model import Vehiculo


def _aplicar_filtros_bitacora(
    db: Session,
    fecha_inicio: Optional[datetime] = None,
    fecha_fin: Optional[datetime] = None,
    usuario_id: Optional[int] = None,
    modulo: Optional[str] = None,
    accion: Optional[str] = None,
    estado: Optional[str] = None,
):
    query = db.query(Bitacora).options(joinedload(Bitacora.usuario))

    if fecha_inicio:
        query = query.filter(Bitacora.fecha >= fecha_inicio)

    if fecha_fin:
        query = query.filter(Bitacora.fecha <= fecha_fin)

    if usuario_id is not None:
        query = query.filter(Bitacora.usuario_id == usuario_id)

    if modulo:
        query = query.filter(Bitacora.modulo.ilike(f"%{modulo.strip()}%"))

    if accion:
        query = query.filter(Bitacora.accion.ilike(f"%{accion.strip()}%"))

    if estado:
        query = query.filter(Bitacora.estado.ilike(f"%{estado.strip()}%"))

    return query.order_by(Bitacora.fecha.desc(), Bitacora.id.desc()).all()


def generar_reporte_bitacora_excel(
    db: Session,
    fecha_inicio: Optional[datetime] = None,
    fecha_fin: Optional[datetime] = None,
    usuario_id: Optional[int] = None,
    modulo: Optional[str] = None,
    accion: Optional[str] = None,
    estado: Optional[str] = None,
) -> BytesIO:
    registros = _aplicar_filtros_bitacora(
        db=db,
        fecha_inicio=fecha_inicio,
        fecha_fin=fecha_fin,
        usuario_id=usuario_id,
        modulo=modulo,
        accion=accion,
        estado=estado,
    )

    wb = Workbook()
    ws = wb.active
    ws.title = "Reporte Bitácora"

    ws.merge_cells("A1:J1")
    ws["A1"] = "REPORTE DE BITÁCORA DEL SISTEMA"
    ws["A1"].font = Font(bold=True, size=16, color="FFFFFF")
    ws["A1"].fill = PatternFill("solid", fgColor="1E293B")
    ws["A1"].alignment = Alignment(horizontal="center")

    headers = [
        "ID",
        "Usuario ID",
        "Usuario",
        "Acción",
        "Módulo",
        "Descripción",
        "Método HTTP",
        "Ruta",
        "IP",
        "Estado",
        "Fecha",
    ]

    ws.append([])
    ws.append(headers)

    header_fill = PatternFill("solid", fgColor="4F46E5")
    header_font = Font(bold=True, color="FFFFFF")
    thin = Side(border_style="thin", color="CBD5E1")
    border = Border(left=thin, right=thin, top=thin, bottom=thin)

    for cell in ws[3]:
        cell.fill = header_fill
        cell.font = header_font
        cell.alignment = Alignment(horizontal="center")
        cell.border = border

    for item in registros:
        usuario_nombre = "-"
        if item.usuario:
            nombre = f"{item.usuario.nombres or ''} {item.usuario.apellidos or ''}".strip()
            usuario_nombre = nombre or item.usuario.username or item.usuario.email or "-"

        ws.append([
            item.id,
            item.usuario_id,
            usuario_nombre,
            item.accion or "-",
            item.modulo or "-",
            item.descripcion or "-",
            item.metodo_http or "-",
            item.ruta or "-",
            item.ip or "-",
            item.estado or "-",
            item.fecha.strftime("%d/%m/%Y %H:%M:%S") if item.fecha else "-",
        ])

    for row in ws.iter_rows(min_row=4):
        for cell in row:
            cell.border = border
            cell.alignment = Alignment(vertical="top", wrap_text=True)

    widths = [8, 12, 25, 18, 20, 45, 14, 35, 18, 14, 22]
    for idx, width in enumerate(widths, start=1):
        ws.column_dimensions[chr(64 + idx)].width = width

    output = BytesIO()
    wb.save(output)
    output.seek(0)
    return output


def generar_reporte_bitacora_pdf(
    db: Session,
    fecha_inicio: Optional[datetime] = None,
    fecha_fin: Optional[datetime] = None,
    usuario_id: Optional[int] = None,
    modulo: Optional[str] = None,
    accion: Optional[str] = None,
    estado: Optional[str] = None,
) -> BytesIO:
    registros = _aplicar_filtros_bitacora(
        db=db,
        fecha_inicio=fecha_inicio,
        fecha_fin=fecha_fin,
        usuario_id=usuario_id,
        modulo=modulo,
        accion=accion,
        estado=estado,
    )

    output = BytesIO()
    doc = SimpleDocTemplate(
        output,
        pagesize=landscape(A4),
        rightMargin=20,
        leftMargin=20,
        topMargin=25,
        bottomMargin=25,
    )

    styles = getSampleStyleSheet()
    elements = []

    title = Paragraph("REPORTE DE BITÁCORA DEL SISTEMA", styles["Title"])
    elements.append(title)
    elements.append(Spacer(1, 12))

    data = [[
        "ID",
        "Usuario",
        "Acción",
        "Módulo",
        "Descripción",
        "Método",
        "Estado",
        "Fecha",
    ]]

    for item in registros:
        usuario_nombre = "-"
        if item.usuario:
            nombre = f"{item.usuario.nombres or ''} {item.usuario.apellidos or ''}".strip()
            usuario_nombre = nombre or item.usuario.username or item.usuario.email or "-"

        data.append([
            str(item.id),
            usuario_nombre[:25],
            item.accion or "-",
            item.modulo or "-",
            (item.descripcion or "-")[:60],
            item.metodo_http or "-",
            item.estado or "-",
            item.fecha.strftime("%d/%m/%Y %H:%M") if item.fecha else "-",
        ])

    table = Table(data, repeatRows=1)

    table.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#1E293B")),
        ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
        ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"),
        ("FONTSIZE", (0, 0), (-1, -1), 8),
        ("GRID", (0, 0), (-1, -1), 0.4, colors.HexColor("#CBD5E1")),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#F8FAFC")]),
    ]))

    elements.append(table)
    doc.build(elements)

    output.seek(0)
    return output
def _aplicar_filtros_pagos(
    db: Session,
    fecha_inicio: Optional[datetime] = None,
    fecha_fin: Optional[datetime] = None,
    estado: Optional[str] = None,
    metodo_pago_id: Optional[int] = None,
    usuario_id: Optional[int] = None,
    confirmada: Optional[bool] = None,
):
    query = db.query(PagoTransaccion).options(
        joinedload(PagoTransaccion.usuario),
        joinedload(PagoTransaccion.metodo_pago),
    )

    if fecha_inicio:
        query = query.filter(PagoTransaccion.fecha_creacion >= fecha_inicio)

    if fecha_fin:
        query = query.filter(PagoTransaccion.fecha_creacion <= fecha_fin)

    if estado:
        query = query.filter(PagoTransaccion.estado.ilike(f"%{estado.strip()}%"))

    if metodo_pago_id is not None:
        query = query.filter(PagoTransaccion.metodo_pago_id == metodo_pago_id)

    if usuario_id is not None:
        query = query.filter(PagoTransaccion.usuario_id == usuario_id)

    if confirmada is not None:
        query = query.filter(PagoTransaccion.confirmada == confirmada)

    return query.order_by(PagoTransaccion.fecha_creacion.desc(), PagoTransaccion.id.desc()).all()


def generar_reporte_pagos_excel(
    db: Session,
    fecha_inicio: Optional[datetime] = None,
    fecha_fin: Optional[datetime] = None,
    estado: Optional[str] = None,
    metodo_pago_id: Optional[int] = None,
    usuario_id: Optional[int] = None,
    confirmada: Optional[bool] = None,
) -> BytesIO:
    registros = _aplicar_filtros_pagos(
        db=db,
        fecha_inicio=fecha_inicio,
        fecha_fin=fecha_fin,
        estado=estado,
        metodo_pago_id=metodo_pago_id,
        usuario_id=usuario_id,
        confirmada=confirmada,
    )

    wb = Workbook()
    ws = wb.active
    ws.title = "Reporte Pagos"

    ws.merge_cells("A1:L1")
    ws["A1"] = "REPORTE DE PAGOS DEL SISTEMA"
    ws["A1"].font = Font(bold=True, size=16, color="FFFFFF")
    ws["A1"].fill = PatternFill("solid", fgColor="1E293B")
    ws["A1"].alignment = Alignment(horizontal="center")

    headers = [
        "ID", "Cobro ID", "Usuario", "Método de pago", "Proveedor",
        "Tipo", "Monto", "Moneda", "Estado", "Confirmada",
        "Fecha confirmación", "Fecha creación",
    ]

    ws.append([])
    ws.append(headers)

    header_fill = PatternFill("solid", fgColor="16A34A")
    header_font = Font(bold=True, color="FFFFFF")
    thin = Side(border_style="thin", color="CBD5E1")
    border = Border(left=thin, right=thin, top=thin, bottom=thin)

    for cell in ws[3]:
        cell.fill = header_fill
        cell.font = header_font
        cell.alignment = Alignment(horizontal="center")
        cell.border = border

    total_monto = 0

    for item in registros:
        usuario_nombre = "-"
        if item.usuario:
            nombre = f"{item.usuario.nombres or ''} {item.usuario.apellidos or ''}".strip()
            usuario_nombre = nombre or item.usuario.username or item.usuario.email or "-"

        metodo_nombre = item.metodo_pago.nombre if item.metodo_pago else "-"

        total_monto += item.monto or 0

        ws.append([
            item.id,
            item.cobro_id,
            usuario_nombre,
            metodo_nombre,
            item.proveedor or "-",
            item.tipo or "-",
            item.monto or 0,
            item.moneda or "-",
            item.estado or "-",
            "Sí" if item.confirmada else "No",
            item.fecha_confirmacion.strftime("%d/%m/%Y %H:%M:%S") if item.fecha_confirmacion else "-",
            item.fecha_creacion.strftime("%d/%m/%Y %H:%M:%S") if item.fecha_creacion else "-",
        ])

    ws.append([])
    ws.append(["", "", "", "", "", "TOTAL", total_monto])

    for row in ws.iter_rows(min_row=4):
        for cell in row:
            cell.border = border
            cell.alignment = Alignment(vertical="top", wrap_text=True)

    widths = [8, 12, 25, 22, 16, 14, 12, 10, 16, 14, 22, 22]
    for idx, width in enumerate(widths, start=1):
        ws.column_dimensions[chr(64 + idx)].width = width

    output = BytesIO()
    wb.save(output)
    output.seek(0)
    return output


def generar_reporte_pagos_pdf(
    db: Session,
    fecha_inicio: Optional[datetime] = None,
    fecha_fin: Optional[datetime] = None,
    estado: Optional[str] = None,
    metodo_pago_id: Optional[int] = None,
    usuario_id: Optional[int] = None,
    confirmada: Optional[bool] = None,
) -> BytesIO:
    registros = _aplicar_filtros_pagos(
        db=db,
        fecha_inicio=fecha_inicio,
        fecha_fin=fecha_fin,
        estado=estado,
        metodo_pago_id=metodo_pago_id,
        usuario_id=usuario_id,
        confirmada=confirmada,
    )

    output = BytesIO()
    doc = SimpleDocTemplate(
        output,
        pagesize=landscape(A4),
        rightMargin=20,
        leftMargin=20,
        topMargin=25,
        bottomMargin=25,
    )

    styles = getSampleStyleSheet()
    elements = []

    elements.append(Paragraph("REPORTE DE PAGOS DEL SISTEMA", styles["Title"]))
    elements.append(Spacer(1, 12))

    total_monto = sum(item.monto or 0 for item in registros)
    elements.append(Paragraph(f"Total registrado: {total_monto:.2f} BOB", styles["Normal"]))
    elements.append(Spacer(1, 12))

    data = [[
        "ID", "Usuario", "Método", "Monto", "Moneda",
        "Estado", "Confirmada", "Fecha",
    ]]

    for item in registros:
        usuario_nombre = "-"
        if item.usuario:
            nombre = f"{item.usuario.nombres or ''} {item.usuario.apellidos or ''}".strip()
            usuario_nombre = nombre or item.usuario.username or item.usuario.email or "-"

        metodo_nombre = item.metodo_pago.nombre if item.metodo_pago else "-"

        data.append([
            str(item.id),
            usuario_nombre[:25],
            metodo_nombre[:20],
            f"{item.monto or 0:.2f}",
            item.moneda or "-",
            item.estado or "-",
            "Sí" if item.confirmada else "No",
            item.fecha_creacion.strftime("%d/%m/%Y %H:%M") if item.fecha_creacion else "-",
        ])

    table = Table(data, repeatRows=1)

    table.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#1E293B")),
        ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
        ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"),
        ("FONTSIZE", (0, 0), (-1, -1), 8),
        ("GRID", (0, 0), (-1, -1), 0.4, colors.HexColor("#CBD5E1")),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#F8FAFC")]),
    ]))

    elements.append(table)
    doc.build(elements)

    output.seek(0)
    return output
def _aplicar_filtros_solicitudes(
    db: Session,
    fecha_inicio: Optional[datetime] = None,
    fecha_fin: Optional[datetime] = None,
    estado: Optional[str] = None,
    estado_asignacion: Optional[str] = None,
    prioridad: Optional[str] = None,
    activo: Optional[bool] = None,
):
    query = db.query(SolicitudEmergencia).options(
        joinedload(SolicitudEmergencia.cliente),
        joinedload(SolicitudEmergencia.taller),
        joinedload(SolicitudEmergencia.vehiculo),
        joinedload(SolicitudEmergencia.asignacion_tecnico),
        joinedload(SolicitudEmergencia.metricas),
        joinedload(SolicitudEmergencia.servicio_realizado),
        joinedload(SolicitudEmergencia.cobro),
    )

    if fecha_inicio:
        query = query.filter(SolicitudEmergencia.fecha_reporte >= fecha_inicio)

    if fecha_fin:
        query = query.filter(SolicitudEmergencia.fecha_reporte <= fecha_fin)

    if estado:
        query = query.filter(SolicitudEmergencia.estado.ilike(f"%{estado.strip()}%"))

    if estado_asignacion:
        query = query.filter(
            SolicitudEmergencia.estado_asignacion.ilike(f"%{estado_asignacion.strip()}%")
        )

    if prioridad:
        query = query.filter(SolicitudEmergencia.prioridad.ilike(f"%{prioridad.strip()}%"))

    if activo is not None:
        query = query.filter(SolicitudEmergencia.activo == activo)

    return query.order_by(
        SolicitudEmergencia.fecha_reporte.desc(),
        SolicitudEmergencia.id.desc()
    ).all()


def generar_reporte_solicitudes_excel(
    db: Session,
    fecha_inicio: Optional[datetime] = None,
    fecha_fin: Optional[datetime] = None,
    estado: Optional[str] = None,
    estado_asignacion: Optional[str] = None,
    prioridad: Optional[str] = None,
    activo: Optional[bool] = None,
) -> BytesIO:
    registros = _aplicar_filtros_solicitudes(
        db=db,
        fecha_inicio=fecha_inicio,
        fecha_fin=fecha_fin,
        estado=estado,
        estado_asignacion=estado_asignacion,
        prioridad=prioridad,
        activo=activo,
    )

    wb = Workbook()
    ws = wb.active
    ws.title = "Reporte Solicitudes"

    ws.merge_cells("A1:O1")
    ws["A1"] = "REPORTE DE SOLICITUDES DEL SISTEMA"
    ws["A1"].font = Font(bold=True, size=16, color="FFFFFF")
    ws["A1"].fill = PatternFill("solid", fgColor="1E293B")
    ws["A1"].alignment = Alignment(horizontal="center")

    headers = [
        "ID",
        "Cliente",
        "Vehículo ID",
        "Taller",
        "Título",
        "Tipo problema",
        "Prioridad",
        "Estado",
        "Estado asignación",
        "Dirección",
        "Tiempo estimado",
        "Total cobro",
        "Estado pago",
        "Activo",
        "Fecha reporte",
    ]

    ws.append([])
    ws.append(headers)

    header_fill = PatternFill("solid", fgColor="7C3AED")
    header_font = Font(bold=True, color="FFFFFF")
    thin = Side(border_style="thin", color="CBD5E1")
    border = Border(left=thin, right=thin, top=thin, bottom=thin)

    for cell in ws[3]:
        cell.fill = header_fill
        cell.font = header_font
        cell.alignment = Alignment(horizontal="center")
        cell.border = border

    total_cobros = 0

    for item in registros:
        cliente_nombre = "-"
        if item.cliente:
            nombre = f"{item.cliente.nombres or ''} {item.cliente.apellidos or ''}".strip()
            cliente_nombre = nombre or item.cliente.username or item.cliente.email or "-"

        taller_nombre = item.taller.nombre if item.taller else "-"

        total_cobro = item.cobro.total if item.cobro else 0
        estado_pago = item.cobro.estado_pago if item.cobro else "-"

        total_cobros += total_cobro or 0

        ws.append([
            item.id,
            cliente_nombre,
            item.vehiculo_id,
            taller_nombre,
            item.titulo or "-",
            item.tipo_problema_reportado or "-",
            item.prioridad or "-",
            item.estado or "-",
            item.estado_asignacion or "-",
            item.direccion_referencia or "-",
            item.tiempo_estimado_min or "-",
            total_cobro or 0,
            estado_pago,
            "Sí" if item.activo else "No",
            item.fecha_reporte.strftime("%d/%m/%Y %H:%M:%S") if item.fecha_reporte else "-",
        ])

    ws.append([])
    ws.append(["", "", "", "", "", "", "", "", "", "", "TOTAL COBRADO", total_cobros])

    for row in ws.iter_rows(min_row=4):
        for cell in row:
            cell.border = border
            cell.alignment = Alignment(vertical="top", wrap_text=True)

    widths = [8, 28, 12, 24, 30, 22, 16, 18, 22, 35, 16, 14, 16, 10, 22]

    for idx, width in enumerate(widths, start=1):
        ws.column_dimensions[chr(64 + idx)].width = width

    output = BytesIO()
    wb.save(output)
    output.seek(0)
    return output


def generar_reporte_solicitudes_pdf(
    db: Session,
    fecha_inicio: Optional[datetime] = None,
    fecha_fin: Optional[datetime] = None,
    estado: Optional[str] = None,
    estado_asignacion: Optional[str] = None,
    prioridad: Optional[str] = None,
    activo: Optional[bool] = None,
) -> BytesIO:
    registros = _aplicar_filtros_solicitudes(
        db=db,
        fecha_inicio=fecha_inicio,
        fecha_fin=fecha_fin,
        estado=estado,
        estado_asignacion=estado_asignacion,
        prioridad=prioridad,
        activo=activo,
    )

    output = BytesIO()

    doc = SimpleDocTemplate(
        output,
        pagesize=landscape(A4),
        rightMargin=20,
        leftMargin=20,
        topMargin=25,
        bottomMargin=25,
    )

    styles = getSampleStyleSheet()
    elements = []

    elements.append(Paragraph("REPORTE DE SOLICITUDES DEL SISTEMA", styles["Title"]))
    elements.append(Spacer(1, 12))

    total_cobros = sum(item.cobro.total or 0 for item in registros if item.cobro)

    elements.append(
        Paragraph(f"Total solicitudes: {len(registros)}", styles["Normal"])
    )
    elements.append(
        Paragraph(f"Total cobrado: {total_cobros:.2f} BOB", styles["Normal"])
    )
    elements.append(Spacer(1, 12))

    data = [[
        "ID",
        "Cliente",
        "Título",
        "Prioridad",
        "Estado",
        "Asignación",
        "Taller",
        "Total",
        "Fecha",
    ]]

    for item in registros:
        cliente_nombre = "-"
        if item.cliente:
            nombre = f"{item.cliente.nombres or ''} {item.cliente.apellidos or ''}".strip()
            cliente_nombre = nombre or item.cliente.username or item.cliente.email or "-"

        taller_nombre = item.taller.nombre if item.taller else "-"
        total_cobro = item.cobro.total if item.cobro else 0

        data.append([
            str(item.id),
            cliente_nombre[:22],
            (item.titulo or "-")[:28],
            item.prioridad or "-",
            item.estado or "-",
            item.estado_asignacion or "-",
            taller_nombre[:20],
            f"{total_cobro or 0:.2f}",
            item.fecha_reporte.strftime("%d/%m/%Y %H:%M") if item.fecha_reporte else "-",
        ])

    table = Table(data, repeatRows=1)

    table.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#1E293B")),
        ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
        ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"),
        ("FONTSIZE", (0, 0), (-1, -1), 8),
        ("GRID", (0, 0), (-1, -1), 0.4, colors.HexColor("#CBD5E1")),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("ROWBACKGROUNDS", (0, 1), (-1, -1), [
            colors.white,
            colors.HexColor("#F8FAFC"),
        ]),
    ]))

    elements.append(table)
    doc.build(elements)

    output.seek(0)
    return output
def _aplicar_filtros_vehiculos(
    db: Session,
    activo: Optional[bool] = None,
    tipo_vehiculo_id: Optional[int] = None,
    usuario_id: Optional[int] = None,
):
    query = db.query(Vehiculo).options(
        joinedload(Vehiculo.usuario),
        joinedload(Vehiculo.tipo_vehiculo),
    )

    if activo is not None:
        query = query.filter(Vehiculo.activo == activo)

    if tipo_vehiculo_id is not None:
        query = query.filter(Vehiculo.tipo_vehiculo_id == tipo_vehiculo_id)

    if usuario_id is not None:
        query = query.filter(Vehiculo.usuario_id == usuario_id)

    return query.order_by(
        Vehiculo.created_at.desc(),
        Vehiculo.id.desc(),
    ).all()
def generar_reporte_vehiculos_excel(
    db: Session,
    activo: Optional[bool] = None,
    tipo_vehiculo_id: Optional[int] = None,
    usuario_id: Optional[int] = None,
) -> BytesIO:
    registros = _aplicar_filtros_vehiculos(
        db=db,
        activo=activo,
        tipo_vehiculo_id=tipo_vehiculo_id,
        usuario_id=usuario_id,
    )

    wb = Workbook()
    ws = wb.active
    ws.title = "Reporte Vehículos"

    ws.merge_cells("A1:J1")
    ws["A1"] = "REPORTE DE VEHÍCULOS DEL SISTEMA"
    ws["A1"].font = Font(bold=True, size=16, color="FFFFFF")
    ws["A1"].fill = PatternFill("solid", fgColor="1E293B")
    ws["A1"].alignment = Alignment(horizontal="center")

    headers = [
        "ID",
        "Usuario",
        "Tipo",
        "Marca",
        "Modelo",
        "Placa",
        "Color",
        "Año",
        "Activo",
        "Fecha registro",
    ]

    ws.append([])
    ws.append(headers)

    header_fill = PatternFill("solid", fgColor="0EA5E9")
    header_font = Font(bold=True, color="FFFFFF")
    thin = Side(border_style="thin", color="CBD5E1")
    border = Border(left=thin, right=thin, top=thin, bottom=thin)

    for cell in ws[3]:
        cell.fill = header_fill
        cell.font = header_font
        cell.alignment = Alignment(horizontal="center")
        cell.border = border

    total_activos = 0
    total_inactivos = 0

    for item in registros:
        usuario_nombre = "-"
        if item.usuario:
            nombre = f"{item.usuario.nombres or ''} {item.usuario.apellidos or ''}".strip()
            usuario_nombre = nombre or item.usuario.username or item.usuario.email or "-"

        tipo_nombre = item.tipo_vehiculo.nombre if item.tipo_vehiculo else "-"

        if item.activo:
            total_activos += 1
        else:
            total_inactivos += 1

        ws.append([
            item.id,
            usuario_nombre,
            tipo_nombre,
            item.marca or "-",
            item.modelo or "-",
            item.placa or "-",
            item.color or "-",
            item.anio or "-",
            "Sí" if item.activo else "No",
            item.created_at.strftime("%d/%m/%Y %H:%M:%S") if item.created_at else "-",
        ])

    ws.append([])
    ws.append(["", "", "", "", "", "", "TOTAL", len(registros)])
    ws.append(["", "", "", "", "", "", "ACTIVOS", total_activos])
    ws.append(["", "", "", "", "", "", "INACTIVOS", total_inactivos])

    for row in ws.iter_rows(min_row=4):
        for cell in row:
            cell.border = border
            cell.alignment = Alignment(vertical="top", wrap_text=True)

    widths = [8, 28, 22, 18, 18, 16, 16, 10, 12, 22]
    for idx, width in enumerate(widths, start=1):
        ws.column_dimensions[chr(64 + idx)].width = width

    output = BytesIO()
    wb.save(output)
    output.seek(0)
    return output


def generar_reporte_vehiculos_pdf(
    db: Session,
    activo: Optional[bool] = None,
    tipo_vehiculo_id: Optional[int] = None,
    usuario_id: Optional[int] = None,
) -> BytesIO:
    registros = _aplicar_filtros_vehiculos(
        db=db,
        activo=activo,
        tipo_vehiculo_id=tipo_vehiculo_id,
        usuario_id=usuario_id,
    )

    output = BytesIO()

    doc = SimpleDocTemplate(
        output,
        pagesize=landscape(A4),
        rightMargin=20,
        leftMargin=20,
        topMargin=25,
        bottomMargin=25,
    )

    styles = getSampleStyleSheet()
    elements = []

    elements.append(Paragraph("REPORTE DE VEHÍCULOS DEL SISTEMA", styles["Title"]))
    elements.append(Spacer(1, 12))

    total_activos = sum(1 for item in registros if item.activo)
    total_inactivos = len(registros) - total_activos

    elements.append(Paragraph(f"Total vehículos: {len(registros)}", styles["Normal"]))
    elements.append(Paragraph(f"Activos: {total_activos}", styles["Normal"]))
    elements.append(Paragraph(f"Inactivos: {total_inactivos}", styles["Normal"]))
    elements.append(Spacer(1, 12))

    data = [[
        "ID",
        "Usuario",
        "Tipo",
        "Marca",
        "Modelo",
        "Placa",
        "Activo",
        "Fecha",
    ]]

    for item in registros:
        usuario_nombre = "-"
        if item.usuario:
            nombre = f"{item.usuario.nombres or ''} {item.usuario.apellidos or ''}".strip()
            usuario_nombre = nombre or item.usuario.username or item.usuario.email or "-"

        tipo_nombre = item.tipo_vehiculo.nombre if item.tipo_vehiculo else "-"

        data.append([
            str(item.id),
            usuario_nombre[:22],
            tipo_nombre[:18],
            (item.marca or "-")[:15],
            (item.modelo or "-")[:15],
            item.placa or "-",
            "Sí" if item.activo else "No",
            item.created_at.strftime("%d/%m/%Y") if item.created_at else "-",
        ])

    table = Table(data, repeatRows=1)

    table.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#1E293B")),
        ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
        ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"),
        ("FONTSIZE", (0, 0), (-1, -1), 8),
        ("GRID", (0, 0), (-1, -1), 0.4, colors.HexColor("#CBD5E1")),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("ROWBACKGROUNDS", (0, 1), (-1, -1), [
            colors.white,
            colors.HexColor("#F8FAFC"),
        ]),
    ]))

    elements.append(table)
    doc.build(elements)

    output.seek(0)
    return output