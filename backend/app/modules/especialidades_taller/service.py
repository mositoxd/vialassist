from typing import Optional

from sqlalchemy.orm import Session
from sqlalchemy import or_

from app.modules.especialidades_taller.model import EspecialidadTaller
from app.modules.especialidades_taller.schema import (
    EspecialidadTallerCreate,
    EspecialidadTallerUpdate,
)


def listar_especialidades(
    db: Session,
    page: int = 1,
    size: int = 10,
    search: Optional[str] = None,
    activo: Optional[bool] = None,
):
    query = db.query(EspecialidadTaller)

    if search:
        like = f"%{search.strip()}%"
        query = query.filter(
            or_(
                EspecialidadTaller.nombre.ilike(like),
                EspecialidadTaller.descripcion.ilike(like),
            )
        )

    if activo is not None:
        query = query.filter(EspecialidadTaller.activo == activo)

    total = query.count()

    items = (
        query
        .order_by(EspecialidadTaller.nombre.asc())
        .offset((page - 1) * size)
        .limit(size)
        .all()
    )

    return {
        "total": total,
        "page": page,
        "size": size,
        "items": items,
    }


def obtener_especialidad(db: Session, especialidad_id: int):
    return db.query(EspecialidadTaller).filter(
        EspecialidadTaller.id == especialidad_id
    ).first()


def crear_especialidad(db: Session, data: EspecialidadTallerCreate):
    existe = db.query(EspecialidadTaller).filter(
        EspecialidadTaller.nombre == data.nombre
    ).first()

    if existe:
        return None

    especialidad = EspecialidadTaller(**data.model_dump())
    db.add(especialidad)
    db.commit()
    db.refresh(especialidad)

    return especialidad


def actualizar_especialidad(
    db: Session,
    especialidad_id: int,
    data: EspecialidadTallerUpdate,
):
    especialidad = obtener_especialidad(db, especialidad_id)

    if not especialidad:
        return None

    for key, value in data.model_dump(exclude_unset=True).items():
        setattr(especialidad, key, value)

    db.commit()
    db.refresh(especialidad)

    return especialidad


def eliminar_especialidad(db: Session, especialidad_id: int):
    especialidad = obtener_especialidad(db, especialidad_id)

    if not especialidad:
        return None

    especialidad.activo = False
    db.commit()
    db.refresh(especialidad)

    return especialidad