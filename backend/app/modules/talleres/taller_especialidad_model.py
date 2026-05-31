from sqlalchemy import Column, Integer, ForeignKey, DateTime
from datetime import datetime

from app.db.database import Base


class TallerEspecialidad(Base):
    __tablename__ = "taller_especialidades"

    taller_id = Column(
        Integer,
        ForeignKey("talleres.id", ondelete="CASCADE"),
        primary_key=True
    )

    especialidad_id = Column(
        Integer,
        ForeignKey("especialidades_taller.id", ondelete="CASCADE"),
        primary_key=True
    )

    fecha_asignacion = Column(DateTime, default=datetime.utcnow)