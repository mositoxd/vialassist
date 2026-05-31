from typing import Optional

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.db.database import get_db
from app.modules.auth.dependencies import get_current_user
from app.modules.usuarios.model import Usuario

from app.modules.talleres.schema import (
    TallerAdminListResponse,
    TallerAdminDetailResponse,
    TallerAdminUpdateRequest,
    TallerCambiarEstadoRequest,
    TallerActualizarComisionRequest,
    TallerAdminRechazarRequest,
)

from app.modules.talleres.service_admin import (
    listar_talleres_admin,
    obtener_taller_admin_por_id,
    actualizar_taller_admin,
    aprobar_taller_admin,
    rechazar_taller_admin,
    cambiar_estado_taller_admin,
    actualizar_comision_taller_admin,
)

router = APIRouter(
    prefix="/admin/talleres",
    tags=["Admin - Talleres"],
)


# =========================
# 📋 LISTAR
# =========================
@router.get(
    "",
    response_model=TallerAdminListResponse,
    status_code=status.HTTP_200_OK,
)
def listar_talleres_admin_route(
    page: int = Query(1, ge=1),
    size: int = Query(10, ge=1, le=100),
    search: Optional[str] = Query(None),
    estado_aprobacion: Optional[str] = Query(None),
    activo: Optional[bool] = Query(None),
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return listar_talleres_admin(
        db=db,
        page=page,
        size=size,
        search=search,
        estado_aprobacion=estado_aprobacion,
        activo=activo,
        usuario_actual=current_user,
    )


# =========================
# 🔍 DETALLE
# =========================
@router.get(
    "/{taller_id}",
    response_model=TallerAdminDetailResponse,
    status_code=status.HTTP_200_OK,
)
def obtener_taller_admin_por_id_route(
    taller_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return obtener_taller_admin_por_id(
        db=db,
        taller_id=taller_id,
        usuario_actual=current_user,
    )


# =========================
# ✏️ ACTUALIZAR
# =========================
@router.patch(
    "/{taller_id}",
    response_model=TallerAdminDetailResponse,
    status_code=status.HTTP_200_OK,
)
def actualizar_taller_admin_route(
    taller_id: int,
    payload: TallerAdminUpdateRequest,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return actualizar_taller_admin(
        db=db,
        taller_id=taller_id,
        payload=payload,
        usuario_actual=current_user,
    )


# =========================
# ✅ APROBAR
# =========================
@router.patch(
    "/{taller_id}/aprobar",
    response_model=TallerAdminDetailResponse,
    status_code=status.HTTP_200_OK,
)
def aprobar_taller_admin_route(
    taller_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return aprobar_taller_admin(
        db=db,
        taller_id=taller_id,
        usuario_actual=current_user,
    )


# =========================
# ❌ RECHAZAR
# =========================
@router.patch(
    "/{taller_id}/rechazar",
    response_model=TallerAdminDetailResponse,
    status_code=status.HTTP_200_OK,
)
def rechazar_taller_admin_route(
    taller_id: int,
    payload: TallerAdminRechazarRequest,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return rechazar_taller_admin(
        db=db,
        taller_id=taller_id,
        payload=payload,
        usuario_actual=current_user,
    )


# =========================
# 🔄 ACTIVAR / DESACTIVAR
# =========================
@router.patch(
    "/{taller_id}/estado",
    response_model=TallerAdminDetailResponse,
    status_code=status.HTTP_200_OK,
)
def cambiar_estado_taller_admin_route(
    taller_id: int,
    payload: TallerCambiarEstadoRequest,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return cambiar_estado_taller_admin(
        db=db,
        taller_id=taller_id,
        payload=payload,
        usuario_actual=current_user,
    )


# =========================
# 💰 COMISIÓN
# =========================
@router.patch(
    "/{taller_id}/comision",
    response_model=TallerAdminDetailResponse,
    status_code=status.HTTP_200_OK,
)
def actualizar_comision_taller_admin_route(
    taller_id: int,
    payload: TallerActualizarComisionRequest,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
):
    return actualizar_comision_taller_admin(
        db=db,
        taller_id=taller_id,
        payload=payload,
        usuario_actual=current_user,
    )