class HistorialSolicitudModel {
  final int id;
  final int solicitudId;
  final int? usuarioId;
  final String? estadoAnterior;
  final String estadoNuevo;
  final String? accion;
  final String? observacion;
  final DateTime fecha;

  HistorialSolicitudModel({
    required this.id,
    required this.solicitudId,
    this.usuarioId,
    this.estadoAnterior,
    required this.estadoNuevo,
    this.accion,
    this.observacion,
    required this.fecha,
  });

  factory HistorialSolicitudModel.fromJson(Map<String, dynamic> json) {
    return HistorialSolicitudModel(
      id: json['id'],
      solicitudId: json['solicitud_id'],
      usuarioId: json['usuario_id'],
      estadoAnterior: json['estado_anterior'],
      estadoNuevo: json['estado_nuevo'],
      accion: json['accion'],
      observacion: json['observacion'],
      fecha: DateTime.parse(json['fecha']),
    );
  }
}