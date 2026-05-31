class TecnicoUpdateRequestModel {
  final String? especialidad;
  final String? observaciones;
  final bool? disponible;
  final bool? activo;

  TecnicoUpdateRequestModel({
    this.especialidad,
    this.observaciones,
    this.disponible,
    this.activo,
  });

  Map<String, dynamic> toJson() {
    return {
      if (especialidad != null) 'especialidad': especialidad,
      if (observaciones != null) 'observaciones': observaciones,
      if (disponible != null) 'disponible': disponible,
      if (activo != null) 'activo': activo,
    };
  }
}

class TecnicoDisponibilidadUpdateRequestModel {
  final bool disponible;

  TecnicoDisponibilidadUpdateRequestModel({
    required this.disponible,
  });

  Map<String, dynamic> toJson() {
    return {
      'disponible': disponible,
    };
  }
}

class TecnicoUbicacionUpdateRequestModel {
  final double latitudActual;
  final double longitudActual;

  TecnicoUbicacionUpdateRequestModel({
    required this.latitudActual,
    required this.longitudActual,
  });

  Map<String, dynamic> toJson() {
    return {
      'latitud_actual': latitudActual,
      'longitud_actual': longitudActual,
    };
  }
}