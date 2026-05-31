class SolicitudAsignacionModel {
  final int id;
  final int solicitudId;
  final int tallerId;
  final int? candidataId;

  final String tipoAsignacion;
  final String estado;

  final double? distanciaKm;
  final int? tiempoEstimadoMin;

  final String? observacion;

  final DateTime fechaAsignacion;
  final DateTime fechaActualizacion;

  SolicitudAsignacionModel({
    required this.id,
    required this.solicitudId,
    required this.tallerId,
    this.candidataId,
    required this.tipoAsignacion,
    required this.estado,
    this.distanciaKm,
    this.tiempoEstimadoMin,
    this.observacion,
    required this.fechaAsignacion,
    required this.fechaActualizacion,
  });

  factory SolicitudAsignacionModel.fromJson(Map<String, dynamic> json) {
    return SolicitudAsignacionModel(
      id: json['id'],
      solicitudId: json['solicitud_id'],
      tallerId: json['taller_id'],
      candidataId: json['candidata_id'],
      tipoAsignacion: json['tipo_asignacion'] ?? 'automatica',
      estado: json['estado'] ?? 'activa',
      distanciaKm: (json['distancia_km'] as num?)?.toDouble(),
      tiempoEstimadoMin: json['tiempo_estimado_min'],
      observacion: json['observacion'],
      fechaAsignacion: DateTime.parse(json['fecha_asignacion']),
      fechaActualizacion: DateTime.parse(json['fecha_actualizacion']),
    );
  }
}