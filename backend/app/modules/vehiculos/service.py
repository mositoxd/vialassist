from fastapi import HTTPException, status
from sqlalchemy.orm import Session, joinedload

from app.modules.vehiculos.model import Vehiculo, TipoVehiculo
from app.modules.vehiculos.schema import VehiculoCreate, VehiculoUpdate
from app.utils.bitacora import registrar_bitacora


def listar_tipos_vehiculo(db: Session, usuario_id: int | None = None):
    tipos = (
        db.query(TipoVehiculo)
        .filter(TipoVehiculo.activo == True)
        .order_by(TipoVehiculo.nombre.asc())
        .all()
    )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_id,
        accion="listar",
        modulo="vehiculos",
        descripcion="Se consultó el listado de tipos de vehículo",
        metodo_http="GET",
        ruta="/vehiculos/tipos/listar",
        estado="exito",
    )
    db.commit()

    return tipos


def crear_vehiculo(db: Session, usuario_id: int, data: VehiculoCreate):
    tipo = db.query(TipoVehiculo).filter(
        TipoVehiculo.id == data.tipo_vehiculo_id,
        TipoVehiculo.activo == True
    ).first()

    if not tipo:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="El tipo de vehículo no existe o está inactivo."
        )

    placa_normalizada = data.placa.strip().upper()

    placa_existente = db.query(Vehiculo).filter(
        Vehiculo.placa == placa_normalizada
    ).first()

    if placa_existente:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Ya existe un vehículo con esa placa."
        )

    try:
        vehiculo = Vehiculo(
            usuario_id=usuario_id,
            tipo_vehiculo_id=data.tipo_vehiculo_id,
            marca=data.marca.strip(),
            modelo=data.modelo.strip(),
            placa=placa_normalizada,
            color=data.color.strip() if data.color else None,
            anio=data.anio,
            activo=True,
        )

        db.add(vehiculo)
        db.flush()

        registrar_bitacora(
            db=db,
            usuario_id=usuario_id,
            accion="crear",
            modulo="vehiculos",
            descripcion=f"Se registró el vehículo placa {vehiculo.placa}",
            metodo_http="POST",
            ruta="/vehiculos",
            estado="exito",
        )

        db.commit()
        db.refresh(vehiculo)
        return vehiculo

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error registrando vehículo: {str(e)}",
        )


def listar_mis_vehiculos(db: Session, usuario_id: int):
    vehiculos = (
        db.query(Vehiculo)
        .options(joinedload(Vehiculo.tipo_vehiculo))
        .filter(Vehiculo.usuario_id == usuario_id)
        .order_by(Vehiculo.created_at.desc())
        .all()
    )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_id,
        accion="listar",
        modulo="vehiculos",
        descripcion="Se consultó el listado de vehículos del usuario",
        metodo_http="GET",
        ruta="/vehiculos/mis-vehiculos",
        estado="exito",
    )
    db.commit()

    return vehiculos


def obtener_mi_vehiculo(db: Session, usuario_id: int, vehiculo_id: int):
    vehiculo = (
        db.query(Vehiculo)
        .options(joinedload(Vehiculo.tipo_vehiculo))
        .filter(
            Vehiculo.id == vehiculo_id,
            Vehiculo.usuario_id == usuario_id
        )
        .first()
    )

    if not vehiculo:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Vehículo no encontrado."
        )

    registrar_bitacora(
        db=db,
        usuario_id=usuario_id,
        accion="ver_detalle",
        modulo="vehiculos",
        descripcion=f"Se consultó el detalle del vehículo ID {vehiculo_id}",
        metodo_http="GET",
        ruta=f"/vehiculos/{vehiculo_id}",
        estado="exito",
    )
    db.commit()

    return vehiculo


def actualizar_mi_vehiculo(
    db: Session,
    usuario_id: int,
    vehiculo_id: int,
    data: VehiculoUpdate
):
    vehiculo = db.query(Vehiculo).filter(
        Vehiculo.id == vehiculo_id,
        Vehiculo.usuario_id == usuario_id
    ).first()

    if not vehiculo:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Vehículo no encontrado."
        )

    placa_anterior = vehiculo.placa

    if data.tipo_vehiculo_id is not None:
        tipo = db.query(TipoVehiculo).filter(
            TipoVehiculo.id == data.tipo_vehiculo_id,
            TipoVehiculo.activo == True
        ).first()

        if not tipo:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="El tipo de vehículo no existe o está inactivo."
            )
        vehiculo.tipo_vehiculo_id = data.tipo_vehiculo_id

    if data.placa is not None:
        nueva_placa = data.placa.strip().upper()

        placa_existente = db.query(Vehiculo).filter(
            Vehiculo.placa == nueva_placa,
            Vehiculo.id != vehiculo_id
        ).first()

        if placa_existente:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Ya existe otro vehículo con esa placa."
            )

        vehiculo.placa = nueva_placa

    if data.marca is not None:
        vehiculo.marca = data.marca.strip()

    if data.modelo is not None:
        vehiculo.modelo = data.modelo.strip()

    if data.color is not None:
        vehiculo.color = data.color.strip() if data.color else None

    if data.anio is not None:
        vehiculo.anio = data.anio

    if data.activo is not None:
        vehiculo.activo = data.activo

    try:
        registrar_bitacora(
            db=db,
            usuario_id=usuario_id,
            accion="actualizar",
            modulo="vehiculos",
            descripcion=f"Se actualizó el vehículo ID {vehiculo_id}. Placa anterior: {placa_anterior}. Placa actual: {vehiculo.placa}",
            metodo_http="PUT",
            ruta=f"/vehiculos/{vehiculo_id}",
            estado="exito",
        )

        db.commit()
        db.refresh(vehiculo)
        return vehiculo

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error actualizando vehículo: {str(e)}",
        )


def inactivar_mi_vehiculo(db: Session, usuario_id: int, vehiculo_id: int):
    vehiculo = db.query(Vehiculo).filter(
        Vehiculo.id == vehiculo_id,
        Vehiculo.usuario_id == usuario_id
    ).first()

    if not vehiculo:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Vehículo no encontrado."
        )

    try:
        vehiculo.activo = False

        registrar_bitacora(
            db=db,
            usuario_id=usuario_id,
            accion="inactivar",
            modulo="vehiculos",
            descripcion=f"Se inactivó el vehículo ID {vehiculo_id}, placa {vehiculo.placa}",
            metodo_http="PATCH",
            ruta=f"/vehiculos/{vehiculo_id}/inactivar",
            estado="exito",
        )

        db.commit()
        db.refresh(vehiculo)
        return vehiculo

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error inactivando vehículo: {str(e)}",
        )


def eliminar_mi_vehiculo(db: Session, usuario_id: int, vehiculo_id: int):
    vehiculo = db.query(Vehiculo).filter(
        Vehiculo.id == vehiculo_id,
        Vehiculo.usuario_id == usuario_id
    ).first()

    if not vehiculo:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Vehículo no encontrado."
        )

    try:
        placa = vehiculo.placa
        db.delete(vehiculo)

        registrar_bitacora(
            db=db,
            usuario_id=usuario_id,
            accion="eliminar",
            modulo="vehiculos",
            descripcion=f"Se eliminó el vehículo ID {vehiculo_id}, placa {placa}",
            metodo_http="DELETE",
            ruta=f"/vehiculos/{vehiculo_id}",
            estado="exito",
        )

        db.commit()

        return {"message": "Vehículo eliminado correctamente."}

    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error eliminando vehículo: {str(e)}",
        )