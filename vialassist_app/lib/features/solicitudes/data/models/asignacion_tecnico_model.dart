class SolicitudAsignacionTecnicoModel {
  final int id;
  final int solicitudId;
  final int tallerId;
  final int tecnicoId;
  final String estado;
  final String? observacion;
  final int? tiempoEstimadoMin;
  final DateTime? fechaAsignacion;
  final DateTime? fechaSalida;
  final DateTime? fechaLlegada;
  final DateTime? fechaInicioDiagnostico;
  final DateTime? fechaInicioReparacion;
  final DateTime? fechaFin;
  final DateTime? fechaActualizacion;
  final bool activo;

  SolicitudAsignacionTecnicoModel({
    required this.id,
    required this.solicitudId,
    required this.tallerId,
    required this.tecnicoId,
    required this.estado,
    this.observacion,
    this.tiempoEstimadoMin,
    this.fechaAsignacion,
    this.fechaSalida,
    this.fechaLlegada,
    this.fechaInicioDiagnostico,
    this.fechaInicioReparacion,
    this.fechaFin,
    this.fechaActualizacion,
    required this.activo,
  });

  factory SolicitudAsignacionTecnicoModel.fromJson(Map<String, dynamic> json) {
    return SolicitudAsignacionTecnicoModel(
      id: json['id'],
      solicitudId: json['solicitud_id'],
      tallerId: json['taller_id'],
      tecnicoId: json['tecnico_id'],
      estado: json['estado'] ?? 'asignado',
      observacion: json['observacion'],
      tiempoEstimadoMin: json['tiempo_estimado_min'],
      fechaAsignacion: json['fecha_asignacion'] != null
          ? DateTime.parse(json['fecha_asignacion'])
          : null,
      fechaSalida: json['fecha_salida'] != null
          ? DateTime.parse(json['fecha_salida'])
          : null,
      fechaLlegada: json['fecha_llegada'] != null
          ? DateTime.parse(json['fecha_llegada'])
          : null,
      fechaInicioDiagnostico: json['fecha_inicio_diagnostico'] != null
          ? DateTime.parse(json['fecha_inicio_diagnostico'])
          : null,
      fechaInicioReparacion: json['fecha_inicio_reparacion'] != null
          ? DateTime.parse(json['fecha_inicio_reparacion'])
          : null,
      fechaFin: json['fecha_fin'] != null
          ? DateTime.parse(json['fecha_fin'])
          : null,
      fechaActualizacion: json['fecha_actualizacion'] != null
          ? DateTime.parse(json['fecha_actualizacion'])
          : null,
      activo: json['activo'] ?? true,
    );
  }
}