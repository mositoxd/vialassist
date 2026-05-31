class SolicitudMetricaModel {
  final int id;
  final int solicitudId;

  final int cantidadCandidatos;
  final int cantidadNotificados;

  final double? distanciaTallerAsignadoKm;
  final int? tiempoEstimadoLlegadaMin;

  final int? tiempoBusquedaMs;
  final int? tiempoHastaPrimerContactoSeg;
  final int? tiempoHastaAsignacionSeg;
  final int? tiempoTotalAtencionSeg;

  final bool huboBusquedaExpandida;

  final DateTime? fechaPrimerContacto;
  final DateTime? fechaAsignacion;
  final DateTime? fechaInicioServicio;
  final DateTime? fechaFinServicio;

  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;

  SolicitudMetricaModel({
    required this.id,
    required this.solicitudId,
    required this.cantidadCandidatos,
    required this.cantidadNotificados,
    this.distanciaTallerAsignadoKm,
    this.tiempoEstimadoLlegadaMin,
    this.tiempoBusquedaMs,
    this.tiempoHastaPrimerContactoSeg,
    this.tiempoHastaAsignacionSeg,
    this.tiempoTotalAtencionSeg,
    required this.huboBusquedaExpandida,
    this.fechaPrimerContacto,
    this.fechaAsignacion,
    this.fechaInicioServicio,
    this.fechaFinServicio,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  factory SolicitudMetricaModel.fromJson(Map<String, dynamic> json) {
    return SolicitudMetricaModel(
      id: json['id'],
      solicitudId: json['solicitud_id'],
      cantidadCandidatos: json['cantidad_candidatos'] ?? 0,
      cantidadNotificados: json['cantidad_notificados'] ?? 0,
      distanciaTallerAsignadoKm:
          (json['distancia_taller_asignado_km'] as num?)?.toDouble(),
      tiempoEstimadoLlegadaMin: json['tiempo_estimado_llegada_min'],
      tiempoBusquedaMs: json['tiempo_busqueda_ms'],
      tiempoHastaPrimerContactoSeg: json['tiempo_hasta_primer_contacto_seg'],
      tiempoHastaAsignacionSeg: json['tiempo_hasta_asignacion_seg'],
      tiempoTotalAtencionSeg: json['tiempo_total_atencion_seg'],
      huboBusquedaExpandida: json['hubo_busqueda_expandida'] ?? false,
      fechaPrimerContacto: json['fecha_primer_contacto'] != null
          ? DateTime.parse(json['fecha_primer_contacto'])
          : null,
      fechaAsignacion: json['fecha_asignacion'] != null
          ? DateTime.parse(json['fecha_asignacion'])
          : null,
      fechaInicioServicio: json['fecha_inicio_servicio'] != null
          ? DateTime.parse(json['fecha_inicio_servicio'])
          : null,
      fechaFinServicio: json['fecha_fin_servicio'] != null
          ? DateTime.parse(json['fecha_fin_servicio'])
          : null,
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
      fechaActualizacion: DateTime.parse(json['fecha_actualizacion']),
    );
  }
}