class SolicitudAsignacionTecnicoModel {
  final int id;
  final int solicitudId;
  final int tallerId;
  final int tecnicoId;
  final String estado;
  final String? observacion;
  final int? tiempoEstimadoMin;
  final DateTime fechaAsignacion;
  final DateTime? fechaSalida;
  final DateTime? fechaLlegada;
  final DateTime? fechaInicioDiagnostico;
  final DateTime? fechaInicioReparacion;
  final DateTime? fechaFin;
  final DateTime fechaActualizacion;
  final bool activo;

  SolicitudAsignacionTecnicoModel({
    required this.id,
    required this.solicitudId,
    required this.tallerId,
    required this.tecnicoId,
    required this.estado,
    this.observacion,
    this.tiempoEstimadoMin,
    required this.fechaAsignacion,
    this.fechaSalida,
    this.fechaLlegada,
    this.fechaInicioDiagnostico,
    this.fechaInicioReparacion,
    this.fechaFin,
    required this.fechaActualizacion,
    required this.activo,
  });

  factory SolicitudAsignacionTecnicoModel.fromJson(Map<String, dynamic> json) {
    return SolicitudAsignacionTecnicoModel(
      id: json['id'],
      solicitudId: json['solicitud_id'],
      tallerId: json['taller_id'],
      tecnicoId: json['tecnico_id'],
      estado: json['estado'] ?? '',
      observacion: json['observacion'],
      tiempoEstimadoMin: json['tiempo_estimado_min'],
      fechaAsignacion: DateTime.parse(json['fecha_asignacion']),
      fechaSalida: json['fecha_salida'] != null
          ? DateTime.tryParse(json['fecha_salida'])
          : null,
      fechaLlegada: json['fecha_llegada'] != null
          ? DateTime.tryParse(json['fecha_llegada'])
          : null,
      fechaInicioDiagnostico: json['fecha_inicio_diagnostico'] != null
          ? DateTime.tryParse(json['fecha_inicio_diagnostico'])
          : null,
      fechaInicioReparacion: json['fecha_inicio_reparacion'] != null
          ? DateTime.tryParse(json['fecha_inicio_reparacion'])
          : null,
      fechaFin: json['fecha_fin'] != null
          ? DateTime.tryParse(json['fecha_fin'])
          : null,
      fechaActualizacion: DateTime.parse(json['fecha_actualizacion']),
      activo: json['activo'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'solicitud_id': solicitudId,
      'taller_id': tallerId,
      'tecnico_id': tecnicoId,
      'estado': estado,
      'observacion': observacion,
      'tiempo_estimado_min': tiempoEstimadoMin,
      'fecha_asignacion': fechaAsignacion.toIso8601String(),
      'fecha_salida': fechaSalida?.toIso8601String(),
      'fecha_llegada': fechaLlegada?.toIso8601String(),
      'fecha_inicio_diagnostico': fechaInicioDiagnostico?.toIso8601String(),
      'fecha_inicio_reparacion': fechaInicioReparacion?.toIso8601String(),
      'fecha_fin': fechaFin?.toIso8601String(),
      'fecha_actualizacion': fechaActualizacion.toIso8601String(),
      'activo': activo,
    };
  }
}