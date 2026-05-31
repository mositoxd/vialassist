from datetime import datetime
from zoneinfo import ZoneInfo

from sqlalchemy import Column, Integer, String, Boolean, DateTime, Text
from sqlalchemy.orm import relationship

from app.db.database import Base


def now_bo():
    return datetime.now(ZoneInfo("America/La_Paz"))


class Especialidad(Base):
    __tablename__ = "especialidades"

    id = Column(Integer, primary_key=True, index=True)
    nombre = Column(String(100), unique=True, nullable=False)
    descripcion = Column(Text, nullable=True)
    activo = Column(Boolean, default=True)

    fecha_registro = Column(DateTime, default=now_bo)
    fecha_actualizacion = Column(
        DateTime,
        default=now_bo,
        onupdate=now_bo,
    )

    tecnicos = relationship("Tecnico", back_populates="especialidad")