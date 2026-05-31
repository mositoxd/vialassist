class TallerActivoModel {
  final int id;
  final String nombre;
  final String? descripcion;
  final String? direccionTaller;
  final double? latitud;
  final double? longitud;
  final int radioCoberturaKm;
  final int capacidadAtencion;
  final bool disponible;
  final bool activo;
  final String estadoAprobacion;

  TallerActivoModel({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.direccionTaller,
    this.latitud,
    this.longitud,
    required this.radioCoberturaKm,
    required this.capacidadAtencion,
    required this.disponible,
    required this.activo,
    required this.estadoAprobacion,
  });

  factory TallerActivoModel.fromJson(Map<String, dynamic> json) {
    return TallerActivoModel(
      id: json['id'] ?? 0,
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'],
      direccionTaller: json['direccion_taller'],
      latitud: _toDouble(json['latitud']),
      longitud: _toDouble(json['longitud']),
      radioCoberturaKm: json['radio_cobertura_km'] ?? 0,
      capacidadAtencion: json['capacidad_atencion'] ?? 0,
      disponible: json['disponible'] ?? false,
      activo: json['activo'] ?? false,
      estadoAprobacion: json['estado_aprobacion'] ?? '',
    );
  }

  bool get tieneUbicacionValida {
    return latitud != null &&
        longitud != null &&
        latitud! >= -90 &&
        latitud! <= 90 &&
        longitud! >= -180 &&
        longitud! <= 180;
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString());
  }
}