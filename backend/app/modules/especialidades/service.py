from typing import Optional
from sqlalchemy.orm import Session

from app.modules.especialidades.model import Especialidad
from app.utils.bitacora import registrar_bitacora


def listar_especialidades(
    db: Session,
    usuario_id: Optional[int] = None,
):
    especialidades = (
        db.query(Especialidad)
        .filter(Especialidad.activo == True)
        .order_by(Especialidad.nombre.asc())
        .all()
    )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_id,
        accion="listar",
        modulo="especialidades",
        descripcion="Se consultó el listado de especialidades activas",
        metodo_http="GET",
        ruta="/especialidades",
        estado="exito",
    )

    db.commit()

    return especialidades