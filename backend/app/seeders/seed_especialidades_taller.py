# 🔥 IMPORTANTE: esto evita errores de relaciones (Taller no encontrado)
import app.db.import_models

from datetime import datetime

from app.db.database import SessionLocal
from app.modules.especialidades_taller.model import EspecialidadTaller


def run():
    db = SessionLocal()

    try:
        especialidades = [
            # 🔧 MECÁNICA GENERAL
            "Mecánica general",
            "Diagnóstico computarizado",
            "Revisión pre-compra",

            # ⚙️ MOTOR
            "Reparación de motor",
            "Cambio de aceite",
            "Sistema de refrigeración",
            "Radiadores",

            # 🚗 SISTEMAS DEL VEHÍCULO
            "Sistema de frenos",
            "Suspensión",
            "Dirección",
            "Transmisión",

            # 🔋 ELÉCTRICO
            "Electricidad automotriz",
            "Baterías",
            "Alternadores",
            "Arranque",

            # ❄️ CONFORT
            "Aire acondicionado",
            "Calefacción",

            # 🛞 RUEDAS
            "Cambio de llantas",
            "Balanceo",
            "Alineación",

            # 🚨 EMERGENCIAS
            "Auxilio en ruta",
            "Remolque",
            "Arranque de batería",
            "Cambio de neumático en ruta",
            "Suministro de combustible",

            # 🚘 CARROCERÍA
            "Chaperío",
            "Pintura automotriz",

            # 🔒 OTROS
            "Cerrajería automotriz",
            "Instalación de accesorios",
            "Sistema GPS",
            "Audio y multimedia",
        ]

        creados = 0
        existentes = 0

        for nombre in especialidades:
            existe = db.query(EspecialidadTaller).filter(
                EspecialidadTaller.nombre == nombre
            ).first()

            if not existe:
                nueva = EspecialidadTaller(
                    nombre=nombre,
                    descripcion=f"Servicio de {nombre.lower()}",
                    activo=True,
                    fecha_registro=datetime.utcnow()
                )
                db.add(nueva)
                creados += 1
            else:
                existentes += 1

        db.commit()

        print(f"[OK] Especialidades creadas: {creados}")
        print(f"[INFO] Ya existentes: {existentes}")

    except Exception as e:
        db.rollback()
        print(f"[ERROR] seed_especialidades_taller: {e}")
        raise

    finally:
        db.close()


if __name__ == "__main__":
    run()