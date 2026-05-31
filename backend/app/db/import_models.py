# =========================
# 🔥 IMPORTAR TODOS LOS MODELOS
# IMPORTANTE:
# Este archivo asegura que SQLAlchemy registre TODAS las relaciones
# antes de usar Session o ejecutar seeders
# =========================


# =========================
# 👤 USUARIOS
# =========================
from app.modules.usuarios import model as usuarios_model


# =========================
# 🚗 VEHÍCULOS
# =========================
from app.modules.vehiculos import model as vehiculos_model


# =========================
# 🧠 ESPECIALIDADES (PRIMERO)
# =========================
from app.modules.especialidades import model as especialidades_model


# =========================
# 🔗 TABLA INTERMEDIA (ANTES DE RELACIONES)
# =========================
from app.modules.talleres import taller_especialidad_model


# =========================
# 🏪 TALLERES
# =========================
from app.modules.talleres import model as talleres_model


# =========================
# 🔗 RELACIÓN ESPECIALIDAD-TALLER
# =========================
from app.modules.especialidades_taller import model as especialidades_taller_model


# =========================
# 👨‍🔧 TÉCNICOS
# =========================
from app.modules.tecnicos import model as tecnicos_model


# =========================
# 🚨 SOLICITUDES (CORE DEL SISTEMA)
# =========================
from app.modules.solicitudes import model as solicitudes_model


# =========================
# 💳 PAGOS
# =========================
from app.modules.pagos import model as pagos_model

# =========================
# ⚠️ IMPORTANTE
# =========================
# Este archivo NO debe tener lógica
# SOLO imports para registrar modelos
