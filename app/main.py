from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.db.database import engine, Base
from app.core.firebase import init_firebase
import app.core.cloudinary_config

# =========================
# MODELOS
# =========================
from app.modules.usuarios import model as usuarios_model
from app.modules.vehiculos import model as vehiculos_model
from app.modules.talleres import model as talleres_model
from app.modules.tecnicos import model as tecnicos_model
from app.modules.especialidades import model as especialidades_model
from app.modules.solicitudes import model as solicitudes_model
from app.modules.pagos import model as pagos_model
from app.modules.talleres import taller_especialidad_model
from app.modules.especialidades_taller import model as especialidades_taller_model
# =========================
# ROUTERS
# =========================
from app.modules.auth.router import router as auth_router
from app.modules.usuarios.router import router as usuarios_router
from app.modules.vehiculos.router import router as vehiculos_router
from app.modules.talleres.router import router as talleres_router
from app.modules.tecnicos.router import router as tecnicos_router
from app.modules.especialidades.router import router as especialidades_router
from app.modules.solicitudes.router import router as solicitudes_router
from app.modules.pagos.router import router as pagos_router
from app.modules.pagos.router_admin import router as pagos_admin_router
from app.modules.notificaciones.router import router as notificaciones_router
from app.modules.usuarios.router_admin import router as usuarios_admin_router
from app.modules.talleres.router_admin import router as talleres_admin_router
from app.modules.solicitudes.router_admin import router as solicitudes_admin_router
from app.modules.solicitudes.router_trazabilidad_admin import router as trazabilidad_admin_router
from app.modules.solicitudes.router_metricas_admin import router as metricas_admin_router
from app.modules.usuarios.router_bitacora import router as bitacora_router
from app.modules.reportes.router import router as reportes_router
from app.modules.reportes.router_dashboard_admin import router as dashboard_router
from app.modules.especialidades_taller.router import router as especialidades_taller_router
from app.modules.solicitudes.websocket import router as solicitudes_ws_router


app = FastAPI(
    title="Sistema de emergencias vehiculares",
    version="1.0.0",
)

# =========================
# DATABASE
# =========================
Base.metadata.create_all(bind=engine)


@app.on_event("startup")
def startup_event():
    try:
        init_firebase()
        print("✅ Firebase inicializado correctamente")
    except Exception as e:
        print(f"❌ Error inicializando Firebase: {e}")


# =========================
# CORS
# =========================
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # En producción cámbialo por tu dominio
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# =========================
# ROUTERS PÚBLICOS / AUTH
# =========================
app.include_router(auth_router)
app.include_router(usuarios_router)
app.include_router(vehiculos_router, prefix="/vehiculos", tags=["Vehículos"])
app.include_router(talleres_router)
app.include_router(tecnicos_router)
app.include_router(especialidades_router)
app.include_router(solicitudes_router)
app.include_router(solicitudes_ws_router)



# =========================
# PAGOS
# =========================
app.include_router(pagos_router)
app.include_router(pagos_admin_router)


# =========================
# ADMIN
# =========================
app.include_router(usuarios_admin_router)
app.include_router(talleres_admin_router)
app.include_router(solicitudes_admin_router)
app.include_router(trazabilidad_admin_router)
app.include_router(metricas_admin_router)
app.include_router(bitacora_router)
app.include_router(reportes_router)
app.include_router(especialidades_taller_router)
app.include_router(dashboard_router)
app.include_router(notificaciones_router)
@app.get("/")
def home():
    return {"mensaje": "Sistema de emergencias vehiculares 🚗🔥"}
