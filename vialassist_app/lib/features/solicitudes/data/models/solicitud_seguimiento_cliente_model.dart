class SolicitudSeguimientoClienteModel {
  final int solicitudId;
  final String estadoSolicitud;
  final String? estadoTecnico;

  final double clienteLatitud;
  final double clienteLongitud;
  final String? direccionReferencia;

  final int? tecnicoId;
  final String? tecnicoNombre;
  final double? tecnicoLatitud;
  final double? tecnicoLongitud;

  SolicitudSeguimientoClienteModel({
    required this.solicitudId,
    required this.estadoSolicitud,
    this.estadoTecnico,
    required this.clienteLatitud,
    required this.clienteLongitud,
    this.direccionReferencia,
    this.tecnicoId,
    this.tecnicoNombre,
    this.tecnicoLatitud,
    this.tecnicoLongitud,
  });

  factory SolicitudSeguimientoClienteModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return SolicitudSeguimientoClienteModel(
      solicitudId: json['solicitud_id'] ?? 0,
      estadoSolicitud: json['estado_solicitud'] ?? '',
      estadoTecnico: json['estado_tecnico'],
      clienteLatitud: _toDouble(json['cliente_latitud']) ?? 0,
      clienteLongitud: _toDouble(json['cliente_longitud']) ?? 0,
      direccionReferencia: json['direccion_referencia'],
      tecnicoId: json['tecnico_id'],
      tecnicoNombre: json['tecnico_nombre'],
      tecnicoLatitud: _toDouble(json['tecnico_latitud']),
      tecnicoLongitud: _toDouble(json['tecnico_longitud']),
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString());
  }
    SolicitudSeguimientoClienteModel copyWith({
    int? solicitudId,
    String? estadoSolicitud,
    String? estadoTecnico,
    double? clienteLatitud,
    double? clienteLongitud,
    String? direccionReferencia,
    int? tecnicoId,
    String? tecnicoNombre,
    double? tecnicoLatitud,
    double? tecnicoLongitud,
  }) {
    return SolicitudSeguimientoClienteModel(
      solicitudId: solicitudId ?? this.solicitudId,
      estadoSolicitud: estadoSolicitud ?? this.estadoSolicitud,
      estadoTecnico: estadoTecnico ?? this.estadoTecnico,
      clienteLatitud: clienteLatitud ?? this.clienteLatitud,
      clienteLongitud: clienteLongitud ?? this.clienteLongitud,
      direccionReferencia: direccionReferencia ?? this.direccionReferencia,
      tecnicoId: tecnicoId ?? this.tecnicoId,
      tecnicoNombre: tecnicoNombre ?? this.tecnicoNombre,
      tecnicoLatitud: tecnicoLatitud ?? this.tecnicoLatitud,
      tecnicoLongitud: tecnicoLongitud ?? this.tecnicoLongitud,
    );
  }
}