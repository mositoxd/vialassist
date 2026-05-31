class NotificacionModel {
  final int id;
  final int usuarioId;
  final int? solicitudId;

  final String titulo;
  final String mensaje;
  final String? tipo;
  final String? canal;
  final String? dataJson;

  final bool leida;
  final bool enviada;

  final DateTime? fechaEnvio;
  final DateTime? fechaLectura;

  NotificacionModel({
    required this.id,
    required this.usuarioId,
    this.solicitudId,
    required this.titulo,
    required this.mensaje,
    this.tipo,
    this.canal,
    this.dataJson,
    required this.leida,
    required this.enviada,
    this.fechaEnvio,
    this.fechaLectura,
  });

  factory NotificacionModel.fromJson(Map<String, dynamic> json) {
    return NotificacionModel(
      id: json['id'] ?? 0,
      usuarioId: json['usuario_id'] ?? 0,
      solicitudId: json['solicitud_id'],
      titulo: json['titulo'] ?? '',
      mensaje: json['mensaje'] ?? '',
      tipo: json['tipo'],
      canal: json['canal'],
      dataJson: json['data_json'],
      leida: json['leida'] ?? false,
      enviada: json['enviada'] ?? false,
      fechaEnvio: _parseDate(json['fecha_envio']),
      fechaLectura: _parseDate(json['fecha_lectura']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}