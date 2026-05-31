class TecnicoModel {
  final int id;
  final int usuarioId;
  final int tallerId;

  final String? codigoTecnico;
  final int? especialidadId;
  final String? especialidad;
  final String? observaciones;

  final bool disponible;
  final bool activo;

  final double? latitudActual;
  final double? longitudActual;
  final DateTime? fechaUltimaUbicacion;
  final DateTime? fechaRegistro;
  final DateTime? fechaActualizacion;

  final Map<String, dynamic>? usuario;
  final Map<String, dynamic>? especialidadData;

  TecnicoModel({
    required this.id,
    required this.usuarioId,
    required this.tallerId,
    this.codigoTecnico,
    this.especialidadId,
    this.especialidad,
    this.observaciones,
    required this.disponible,
    required this.activo,
    this.latitudActual,
    this.longitudActual,
    this.fechaUltimaUbicacion,
    this.fechaRegistro,
    this.fechaActualizacion,
    this.usuario,
    this.especialidadData,
  });

  factory TecnicoModel.fromJson(Map<String, dynamic> json) {
    return TecnicoModel(
      id: _toInt(json['id']) ?? 0,
      usuarioId: _toInt(json['usuario_id']) ?? 0,
      tallerId: _toInt(json['taller_id']) ?? 0,
      codigoTecnico: json['codigo_tecnico']?.toString(),
      especialidadId: _toInt(json['especialidad_id']),
      especialidad: _stringFromDynamic(json['especialidad']),
      observaciones: json['observaciones']?.toString(),
      disponible: json['disponible'] == true,
      activo: json['activo'] == true,
      latitudActual: _toDouble(json['latitud_actual']),
      longitudActual: _toDouble(json['longitud_actual']),
      fechaUltimaUbicacion: _parseDate(json['fecha_ultima_ubicacion']),
      fechaRegistro: _parseDate(json['fecha_registro']),
      fechaActualizacion: _parseDate(json['fecha_actualizacion']),
      usuario: json['usuario'] is Map<String, dynamic>
          ? json['usuario'] as Map<String, dynamic>
          : null,
      especialidadData: json['especialidad'] is Map<String, dynamic>
          ? json['especialidad'] as Map<String, dynamic>
          : null,
    );
  }

  String? get username => usuario?['username']?.toString();
  String? get nombreUsuario => usuario?['nombres']?.toString();
  String? get apellidoUsuario => usuario?['apellidos']?.toString();
  String? get emailUsuario => usuario?['email']?.toString();

  static String? _stringFromDynamic(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is num || value is bool) return value.toString();

    if (value is Map<String, dynamic>) {
      return value['nombre']?.toString() ??
          value['username']?.toString() ??
          value['email']?.toString() ??
          value['nombres']?.toString() ??
          value['id']?.toString();
    }

    return value.toString();
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString());
  }
}