class SolicitudCandidataModel {
  final int id;
  final int solicitudId;
  final int tallerId;
  final int ordenPrioridad;

  final double? distanciaKm;
  final int? radioBaseKm;
  final int? radioPermitidoKm;

  final bool fueraRadioOriginal;
  final bool busquedaExpandida;

  final String estado;
  final bool notificado;

  final DateTime? fechaNotificacion;
  final DateTime? fechaRespuesta;

  final String? observacionRespuesta;

  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;

  SolicitudCandidataModel({
    required this.id,
    required this.solicitudId,
    required this.tallerId,
    required this.ordenPrioridad,
    this.distanciaKm,
    this.radioBaseKm,
    this.radioPermitidoKm,
    required this.fueraRadioOriginal,
    required this.busquedaExpandida,
    required this.estado,
    required this.notificado,
    this.fechaNotificacion,
    this.fechaRespuesta,
    this.observacionRespuesta,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  factory SolicitudCandidataModel.fromJson(Map<String, dynamic> json) {
    return SolicitudCandidataModel(
      id: json['id'],
      solicitudId: json['solicitud_id'],
      tallerId: json['taller_id'],
      ordenPrioridad: json['orden_prioridad'],
      distanciaKm: (json['distancia_km'] as num?)?.toDouble(),
      radioBaseKm: json['radio_base_km'],
      radioPermitidoKm: json['radio_permitido_km'],
      fueraRadioOriginal: json['fuera_radio_original'] ?? false,
      busquedaExpandida: json['busqueda_expandida'] ?? false,
      estado: json['estado'] ?? 'pendiente',
      notificado: json['notificado'] ?? false,
      fechaNotificacion: json['fecha_notificacion'] != null
          ? DateTime.parse(json['fecha_notificacion'])
          : null,
      fechaRespuesta: json['fecha_respuesta'] != null
          ? DateTime.parse(json['fecha_respuesta'])
          : null,
      observacionRespuesta: json['observacion_respuesta'],
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
      fechaActualizacion: DateTime.parse(json['fecha_actualizacion']),
    );
  }
}