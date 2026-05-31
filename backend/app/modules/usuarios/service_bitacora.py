import math
from typing import Optional

from sqlalchemy import or_
from sqlalchemy.orm import Session, joinedload

from app.modules.usuarios.model import Bitacora, Usuario
from app.modules.usuarios.schema import BitacoraListResponse


def listar_bitacora(
    db: Session,
    page: int = 1,
    size: int = 10,
    search: Optional[str] = None,
    modulo: Optional[str] = None,
    estado: Optional[str] = None,
    usuario: Optional[str] = None,
) -> BitacoraListResponse:
    query = db.query(Bitacora).options(
        joinedload(Bitacora.usuario)
    )

    if search:
        search = search.strip()
        query = query.filter(
            or_(
                Bitacora.accion.ilike(f"%{search}%"),
                Bitacora.modulo.ilike(f"%{search}%"),
                Bitacora.descripcion.ilike(f"%{search}%"),
                Bitacora.metodo_http.ilike(f"%{search}%"),
                Bitacora.ruta.ilike(f"%{search}%"),
                Bitacora.ip.ilike(f"%{search}%"),
                Bitacora.estado.ilike(f"%{search}%"),
            )
        )

    if modulo:
        query = query.filter(Bitacora.modulo.ilike(f"%{modulo.strip()}%"))

    if estado:
        query = query.filter(Bitacora.estado.ilike(f"%{estado.strip()}%"))

    if usuario:
        usuario = usuario.strip()
        query = query.join(Bitacora.usuario).filter(
            or_(
                Usuario.username.ilike(f"%{usuario}%"),
                Usuario.email.ilike(f"%{usuario}%"),
                Usuario.nombres.ilike(f"%{usuario}%"),
                Usuario.apellidos.ilike(f"%{usuario}%"),
            )
        )

    total = query.count()
    pages = math.ceil(total / size) if total > 0 else 1

    items = (
        query.order_by(Bitacora.fecha.desc(), Bitacora.id.desc())
        .offset((page - 1) * size)
        .limit(size)
        .all()
    )

    return BitacoraListResponse(
        items=items,
        total=total,
        page=page,
        size=size,
        pages=pages,
    )