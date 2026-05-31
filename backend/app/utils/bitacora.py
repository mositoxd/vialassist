from typing import Optional
from sqlalchemy.orm import Session

from app.modules.usuarios.model import Bitacora


def registrar_bitacora(
    db: Session,
    usuario_id: Optional[int],
    accion: str,
    modulo: str,
    descripcion: str,
    metodo_http: Optional[str] = None,
    ruta: Optional[str] = None,
    ip: Optional[str] = None,
    estado: str = "exito",
    auto_commit: bool = False,  # 🔥 nuevo
) -> None:
    """
    Registra un evento en bitácora.
    """

    if not usuario_id:
        return

    try:
        bitacora = Bitacora(
            usuario_id=usuario_id,
            accion=accion,
            modulo=modulo,
            descripcion=descripcion,
            metodo_http=metodo_http,
            ruta=ruta,
            ip=ip,
            estado=estado,
        )

        db.add(bitacora)

        # 🔥 opcional commit automático
        if auto_commit:
            db.commit()

    except Exception:
        # 🔥 nunca romper la app por bitácora
        db.rollback()