import app.db.import_models

from app.seeders.seed_roles import run as run_roles
from app.seeders.seed_permisos import run as run_permisos
from app.seeders.seed_admin import run as run_admin
from app.seeders.seed_clientes import run as run_clientes
from app.seeders.seed_vehiculos import run as run_vehiculos
from app.seeders.seed_especialidades import run as run_especialidades
from app.seeders.seed_especialidades_taller import run as run_especialidades_taller
from app.seeders.seed_talleres_tecnicos import run as run_talleres_tecnicos
from app.seeders.metodos_pago_seeder import run as run_metodos_pago


def run():
    print("=== INICIANDO SEEDERS ===")

    print("\n[1/9] Roles")
    run_roles()

    print("\n[2/9] Permisos")
    run_permisos()

    print("\n[3/9] Admin")
    run_admin()

    print("\n[4/9] Clientes")
    run_clientes()

    print("\n[5/9] Vehículos")
    run_vehiculos()

    print("\n[6/9] Especialidades técnicas")
    run_especialidades()

    print("\n[7/9] Especialidades de taller")
    run_especialidades_taller()

    print("\n[8/9] Talleres y técnicos")
    run_talleres_tecnicos()

    print("\n[9/9] Métodos de pago")
    run_metodos_pago()

    print("\n=== SEEDERS FINALIZADOS ===")


if __name__ == "__main__":
    run()