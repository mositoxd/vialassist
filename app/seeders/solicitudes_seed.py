import random
from datetime import datetime, timedelta
from faker import Faker

from app.db.database import SessionLocal
import app.db.import_models
from app.modules.usuarios.model import Usuario
from app.modules.vehiculos.model import Vehiculo
from app.modules.talleres.model import Taller
from app.modules.tecnicos.model import Tecnico

from app.modules.solicitudes.model import (
    SolicitudEmergencia,
    SolicitudAsignacion,
    SolicitudAsignacionTecnico,
    SolicitudMetrica,
    HistorialSolicitud,
    SolicitudServicioRealizado,
    SolicitudMaterialUtilizado,
    SolicitudCobro,
)

from app.modules.pagos.model import PagoTransaccion, PagoHistorial

fake = Faker("es_ES")

TOTAL_SOLICITUDES = 150

PROBLEMAS = ["bateria", "motor", "llanta", "choque", "electrico"]
PRIORIDADES = ["baja", "media", "alta", "critica"]

MATERIALES = [
    "Batería auxiliar",
    "Fusible 30A",
    "Cable de arranque",
    "Aceite de motor",
    "Filtro de aceite",
    "Parche de llanta",
    "Válvula de neumático",
    "Refrigerante",
    "Bujía",
    "Correa auxiliar",
]

ESTADOS_FLUJO = [
    "pendiente",
    "en_revision",
    "aceptada",
    "en_proceso",
    "atendido",
    "finalizado",
    "cancelado",
]


def random_fecha_ultimo_anio() -> datetime:
    dias = random.randint(0, 365)
    horas = random.randint(0, 23)
    minutos = random.randint(0, 59)
    return datetime.utcnow() - timedelta(days=dias, hours=horas, minutes=minutos)


def round_money(value: float) -> float:
    return round(float(value), 2)


def crear_historial(db, solicitud_id, usuario_id, estado_anterior, estado_nuevo, accion, observacion, fecha):
    db.add(
        HistorialSolicitud(
            solicitud_id=solicitud_id,
            usuario_id=usuario_id,
            estado_anterior=estado_anterior,
            estado_nuevo=estado_nuevo,
            accion=accion,
            observacion=observacion,
            fecha=fecha,
        )
    )


def run(total: int = TOTAL_SOLICITUDES):
    db = SessionLocal()

    try:
        usuarios = db.query(Usuario).filter(Usuario.activo == True).all()
        vehiculos = db.query(Vehiculo).all()
        talleres = (
            db.query(Taller)
            .filter(
                Taller.activo == True,
                Taller.disponible == True,
                Taller.estado_aprobacion == "aprobado",
            )
            .all()
        )
        tecnicos = db.query(Tecnico).filter(Tecnico.activo == True).all()

        if not usuarios:
            print("No hay usuarios activos.")
            return

        if not vehiculos:
            print("No hay vehículos registrados.")
            return

        if not talleres:
            print("No hay talleres aprobados, activos y disponibles.")
            return

        print(f"Generando {total} solicitudes realistas...")

        creadas = 0
        con_servicio = 0
        con_pago = 0

        for _ in range(total):
            vehiculo = random.choice(vehiculos)
            cliente_id = getattr(vehiculo, "usuario_id", None) or random.choice(usuarios).id

            fecha_reporte = random_fecha_ultimo_anio()
            estado = random.choice(ESTADOS_FLUJO)
            tipo = random.choice(PROBLEMAS)
            prioridad = random.choice(PRIORIDADES)

            taller = None
            tecnico = None

            asignada = estado in {"aceptada", "en_proceso", "atendido", "finalizado"}
            tiene_servicio = estado in {"atendido", "finalizado"}
            esta_pagado = tiene_servicio and random.random() < 0.75

            if asignada:
                taller = random.choice(talleres)
                tecnicos_taller = [t for t in tecnicos if t.taller_id == taller.id]
                tecnico = random.choice(tecnicos_taller) if tecnicos_taller else None

            solicitud = SolicitudEmergencia(
                cliente_id=cliente_id,
                vehiculo_id=vehiculo.id,
                taller_id=taller.id if taller else None,
                titulo=f"Problema de {tipo}",
                descripcion=fake.text(max_nb_chars=180),
                latitud=-17.7833 + random.uniform(-0.08, 0.08),
                longitud=-63.1821 + random.uniform(-0.08, 0.08),
                direccion_referencia=fake.address(),
                tipo_problema_reportado=tipo,
                nivel_urgencia_reportado=random.choice(["baja", "media", "alta"]),
                clasificacion_ia=tipo,
                prioridad=prioridad,
                resumen_ia=f"Posible incidente relacionado con {tipo}. Prioridad {prioridad}.",
                estado=estado,
                estado_asignacion="asignada" if asignada else "buscando",
                tiempo_estimado_min=random.randint(8, 45) if asignada else None,
                fecha_reporte=fecha_reporte,
                fecha_asignacion=fecha_reporte + timedelta(minutes=random.randint(5, 30)) if asignada else None,
                fecha_cierre=fecha_reporte + timedelta(hours=random.randint(2, 72)) if estado in {"finalizado", "cancelado"} else None,
                activo=True,
            )
            db.add(solicitud)
            db.flush()

            db.add(
                SolicitudMetrica(
                    solicitud_id=solicitud.id,
                    cantidad_candidatos=random.randint(1, 5),
                    cantidad_notificados=random.randint(1, 4),
                    distancia_taller_asignado_km=round(random.uniform(1.0, 18.0), 2) if asignada else None,
                    tiempo_estimado_llegada_min=solicitud.tiempo_estimado_min,
                    tiempo_busqueda_ms=random.randint(300, 4000),
                    tiempo_hasta_asignacion_seg=random.randint(120, 2500) if asignada else None,
                    tiempo_total_atencion_seg=random.randint(3600, 172800) if estado in {"finalizado", "cancelado"} else None,
                    hubo_busqueda_expandida=random.choice([True, False]),
                    fecha_primer_contacto=fecha_reporte + timedelta(minutes=random.randint(3, 20)) if asignada else None,
                    fecha_asignacion=solicitud.fecha_asignacion,
                    fecha_inicio_servicio=fecha_reporte + timedelta(minutes=random.randint(30, 90)) if estado in {"en_proceso", "atendido", "finalizado"} else None,
                    fecha_fin_servicio=solicitud.fecha_cierre if estado in {"finalizado", "cancelado"} else None,
                    fecha_creacion=fecha_reporte,
                )
            )

            crear_historial(
                db,
                solicitud.id,
                cliente_id,
                None,
                "pendiente",
                "CREAR_SOLICITUD",
                "Solicitud creada por el cliente desde el seeder.",
                fecha_reporte,
            )

            if asignada and taller:
                asignacion_fecha = solicitud.fecha_asignacion or fecha_reporte + timedelta(minutes=10)

                db.add(
                    SolicitudAsignacion(
                        solicitud_id=solicitud.id,
                        taller_id=taller.id,
                        tipo_asignacion="automatica",
                        estado="finalizada" if estado == "finalizado" else "activa",
                        distancia_km=round(random.uniform(1.0, 18.0), 2),
                        tiempo_estimado_min=solicitud.tiempo_estimado_min,
                        observacion="Asignación generada por seeder.",
                        fecha_asignacion=asignacion_fecha,
                    )
                )

                crear_historial(
                    db,
                    solicitud.id,
                    taller.usuario_id,
                    "pendiente",
                    estado,
                    "ASIGNACION_CONFIRMADA",
                    f"Solicitud asignada al taller {taller.nombre}.",
                    asignacion_fecha,
                )

                if tecnico:
                    estado_tecnico = {
                        "aceptada": "asignado",
                        "en_proceso": random.choice(["en_camino", "llego_al_cliente", "en_diagnostico", "en_reparacion"]),
                        "atendido": "finalizado",
                        "finalizado": "finalizado",
                    }.get(estado, "asignado")

                    db.add(
                        SolicitudAsignacionTecnico(
                            solicitud_id=solicitud.id,
                            taller_id=taller.id,
                            tecnico_id=tecnico.id,
                            estado=estado_tecnico,
                            observacion="Asignación técnica generada por seeder.",
                            tiempo_estimado_min=random.randint(10, 40),
                            fecha_asignacion=asignacion_fecha + timedelta(minutes=5),
                            fecha_salida=asignacion_fecha + timedelta(minutes=12),
                            fecha_llegada=asignacion_fecha + timedelta(minutes=30),
                            fecha_inicio_diagnostico=asignacion_fecha + timedelta(minutes=40),
                            fecha_inicio_reparacion=asignacion_fecha + timedelta(minutes=55),
                            fecha_fin=solicitud.fecha_cierre if estado_tecnico == "finalizado" else None,
                            activo=True,
                        )
                    )

            if tiene_servicio:
                costo_mano_obra = round_money(random.uniform(50, 350))

                servicio = SolicitudServicioRealizado(
                    solicitud_id=solicitud.id,
                    tecnico_id=tecnico.id if tecnico else None,
                    descripcion_trabajo=fake.text(max_nb_chars=160),
                    diagnostico=f"Diagnóstico relacionado con {tipo}.",
                    recomendaciones="Se recomienda revisión preventiva y mantenimiento periódico.",
                    observaciones="Servicio generado automáticamente para pruebas.",
                    requiere_pago=True,
                    costo_mano_obra=costo_mano_obra,
                    total_materiales=0,
                    total_referencial=0,
                    fecha_registro=fecha_reporte + timedelta(hours=random.randint(1, 24)),
                )
                db.add(servicio)
                db.flush()

                total_materiales = 0.0
                for _m in range(random.randint(1, 4)):
                    cantidad = random.randint(1, 3)
                    precio = round_money(random.uniform(10, 180))
                    subtotal = round_money(cantidad * precio)
                    total_materiales += subtotal

                    db.add(
                        SolicitudMaterialUtilizado(
                            servicio_id=servicio.id,
                            nombre_material=random.choice(MATERIALES),
                            descripcion="Material utilizado en atención vehicular.",
                            cantidad=cantidad,
                            unidad=random.choice(["unidad", "pieza", "litro", "juego"]),
                            precio_unitario=precio,
                            subtotal=subtotal,
                            fecha_registro=servicio.fecha_registro,
                        )
                    )

                servicio.total_materiales = round_money(total_materiales)
                servicio.total_referencial = round_money(costo_mano_obra + total_materiales)

                total_cobro = servicio.total_referencial
                comision = round_money(total_cobro * 0.10)
                monto_taller = round_money(total_cobro - comision)

                fecha_pago = solicitud.fecha_cierre or (servicio.fecha_registro + timedelta(hours=2))

                cobro = SolicitudCobro(
                    solicitud_id=solicitud.id,
                    servicio_id=servicio.id,
                    metodo_pago_id=None,
                    subtotal=total_cobro,
                    descuento=0,
                    recargo=0,
                    total=total_cobro,
                    moneda="BOB",
                    porcentaje_comision=10,
                    comision_plataforma=comision,
                    monto_taller=monto_taller,
                    metodo_pago=random.choice(["qr", "efectivo", "transferencia"]) if esta_pagado else None,
                    estado_pago="pagado" if esta_pagado else "pendiente",
                    detalle_cobro="Cobro generado por seeder.",
                    referencia_pago=f"SEED-{solicitud.id}-{random.randint(1000, 9999)}" if esta_pagado else None,
                    fecha_generacion=servicio.fecha_registro,
                    fecha_pago=fecha_pago if esta_pagado else None,
                )
                db.add(cobro)
                db.flush()

                con_servicio += 1

                if esta_pagado:
                    referencia = cobro.referencia_pago

                    db.add(
                        PagoTransaccion(
                            cobro_id=cobro.id,
                            metodo_pago_id=None,
                            usuario_id=cliente_id,
                            proveedor="manual",
                            tipo="pago",
                            monto=cobro.total,
                            moneda="BOB",
                            estado="exitoso",
                            referencia_externa=referencia,
                            mensaje_respuesta="Pago seed confirmado.",
                            confirmada=True,
                            fecha_confirmacion=fecha_pago,
                        )
                    )

                    db.add(
                        PagoTransaccion(
                            cobro_id=cobro.id,
                            metodo_pago_id=None,
                            usuario_id=cliente_id,
                            proveedor="manual",
                            tipo="comision_plataforma",
                            monto=cobro.comision_plataforma,
                            moneda="BOB",
                            estado="exitoso",
                            referencia_externa=referencia,
                            mensaje_respuesta="Comisión seed calculada.",
                            confirmada=True,
                            fecha_confirmacion=fecha_pago,
                        )
                    )

                    db.add(
                        PagoTransaccion(
                            cobro_id=cobro.id,
                            metodo_pago_id=None,
                            usuario_id=cliente_id,
                            proveedor="manual",
                            tipo="monto_taller",
                            monto=cobro.monto_taller,
                            moneda="BOB",
                            estado="exitoso",
                            referencia_externa=referencia,
                            mensaje_respuesta="Monto taller seed confirmado.",
                            confirmada=True,
                            fecha_confirmacion=fecha_pago,
                        )
                    )

                    db.add(
                        PagoHistorial(
                            cobro_id=cobro.id,
                            usuario_id=cliente_id,
                            estado_anterior="pendiente",
                            estado_nuevo="pagado",
                            accion="PAGO_REGISTRADO_SEED",
                            observacion="Pago generado por seeder.",
                            referencia_externa=referencia,
                        )
                    )

                    con_pago += 1

            creadas += 1

            if creadas % 25 == 0:
                print(f"Progreso: {creadas}/{total}")

        db.commit()

        print("Seeder completado correctamente.")
        print(f"Solicitudes creadas: {creadas}")
        print(f"Servicios creados: {con_servicio}")
        print(f"Pagos confirmados: {con_pago}")

    except Exception as e:
        db.rollback()
        print(f"Error ejecutando seeder: {e}")

    finally:
        db.close()


if __name__ == "__main__":
    run()
