from sqlalchemy.orm import Session
from sqlalchemy import func

from app.modules.usuarios.model import Usuario
from app.modules.solicitudes.model import SolicitudEmergencia
from app.modules.vehiculos.model import Vehiculo
from app.modules.pagos.model import PagoTransaccion
from app.modules.talleres.model import Taller


def obtener_dashboard_data(db: Session):
    total_usuarios = db.query(func.count(Usuario.id)).scalar()
    total_talleres = db.query(func.count(Taller.id)).scalar()
    total_solicitudes = db.query(func.count(SolicitudEmergencia.id)).scalar()
    total_vehiculos = db.query(func.count(Vehiculo.id)).scalar()
    total_pagos = db.query(func.count(PagoTransaccion.id)).scalar()

    solicitudes_por_estado = (
        db.query(
            SolicitudEmergencia.estado,
            func.count(SolicitudEmergencia.id),
        )
        .group_by(SolicitudEmergencia.estado)
        .all()
    )

    pagos_por_estado = (
        db.query(
            PagoTransaccion.estado,
            func.count(PagoTransaccion.id),
        )
        .group_by(PagoTransaccion.estado)
        .all()
    )

    return {
        "kpis": {
            "usuarios": total_usuarios,
            "talleres": total_talleres,
            "solicitudes": total_solicitudes,
            "vehiculos": total_vehiculos,
            "pagos": total_pagos,
        },
        "solicitudes_por_estado": solicitudes_por_estado,
        "pagos_por_estado": pagos_por_estado,
    }