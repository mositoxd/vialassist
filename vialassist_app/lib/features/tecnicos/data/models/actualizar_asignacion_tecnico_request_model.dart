class ActualizarAsignacionTecnicoRequestModel {
  final String? estado;
  final String? observacion;
  final int? tiempoEstimadoMin;

  ActualizarAsignacionTecnicoRequestModel({
    this.estado,
    this.observacion,
    this.tiempoEstimadoMin,
  });

  Map<String, dynamic> toJson() {
    return {
      'estado': estado,
      'observacion': observacion,
      'tiempo_estimado_min': tiempoEstimadoMin,
    };
  }
}