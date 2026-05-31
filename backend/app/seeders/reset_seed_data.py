from app.db.database import SessionLocal
from sqlalchemy import text


def run():
    db = SessionLocal()

    try:
        print("=== LIMPIANDO DATOS SEED ===")

        db.execute(text("""
            TRUNCATE TABLE
                taller_especialidades,
                tecnico_especialidades,
                tecnicos,
                talleres,
                usuarios,
                especialidades,
                especialidades_taller,
                metodos_pago
            RESTART IDENTITY CASCADE;
        """))

        db.commit()
        print("[OK] Datos anteriores eliminados")

    except Exception as e:
        db.rollback()
        print(f"[ERROR] reset_seed_data: {e}")
        raise
    finally:
        db.close()


if __name__ == "__main__":
    run()