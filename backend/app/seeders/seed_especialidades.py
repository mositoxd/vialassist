from app.db.database import SessionLocal
from app.modules.especialidades.model import Especialidad


ESPECIALIDADES_BASE = [
    {
        "nombre": "Baterías",
        "descripcion": "Atención de fallas relacionadas con baterías y arranque.",
    },
    {
        "nombre": "Electricidad automotriz",
        "descripcion": "Diagnóstico y reparación de sistemas eléctricos del vehículo.",
    },
    {
        "nombre": "Cambio de llantas",
        "descripcion": "Asistencia para pinchazos, cambio e instalación de llantas.",
    },
    {
        "nombre": "Diagnóstico general",
        "descripcion": "Revisión general de fallas mecánicas y eléctricas.",
    },
    {
        "nombre": "Auxilio vial",
        "descripcion": "Atención rápida en carretera y soporte de emergencia.",
    },
    {
        "nombre": "Mecánica general",
        "descripcion": "Mantenimiento y reparación general del vehículo.",
    },
    {
        "nombre": "Frenos y suspensión",
        "descripcion": "Revisión y reparación de frenos, amortiguadores y suspensión.",
    },
    {
        "nombre": "Motor y transmisión",
        "descripcion": "Diagnóstico y reparación de motor y sistema de transmisión.",
    },
]


def run():
    db = SessionLocal()

    try:
        creadas = 0
        existentes = 0

        for item in ESPECIALIDADES_BASE:
            existe = (
                db.query(Especialidad)
                .filter(Especialidad.nombre.ilike(item["nombre"]))
                .first()
            )

            if existe:
                existentes += 1
                existe.descripcion = item["descripcion"]
                existe.activo = True
                continue

            db.add(
                Especialidad(
                    nombre=item["nombre"],
                    descripcion=item["descripcion"],
                    activo=True,
                )
            )
            creadas += 1

        db.commit()

        print("[OK] Seeder de especialidades completado")
        print(f"  Especialidades creadas: {creadas}")
        print(f"  Especialidades existentes/actualizadas: {existentes}")

    except Exception as e:
        db.rollback()
        print(f"[ERROR] seed_especialidades: {e}")
        raise
    finally:
        db.close()


if __name__ == "__main__":
    run()