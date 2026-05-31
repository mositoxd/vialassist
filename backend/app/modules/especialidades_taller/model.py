from sqlalchemy import Column, Integer, String, Boolean, DateTime
from sqlalchemy.orm import relationship
from datetime import datetime

from app.db.database import Base
from app.modules.talleres.taller_especialidad_model import TallerEspecialidad


class EspecialidadTaller(Base):
    __tablename__ = "especialidades_taller"

    id = Column(Integer, primary_key=True, index=True)
    nombre = Column(String(100), nullable=False, unique=True)
    descripcion = Column(String(255), nullable=True)

    activo = Column(Boolean, default=True)
    fecha_registro = Column(DateTime, default=datetime.utcnow)

    talleres = relationship(
        "Taller",
        secondary=TallerEspecialidad.__table__,
        back_populates="especialidades",
    )