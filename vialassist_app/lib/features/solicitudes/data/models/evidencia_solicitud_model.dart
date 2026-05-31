class EvidenciaSolicitudModel {
  final int id;
  final int solicitudId;
  final String tipo;
  final String? urlArchivo;
  final String? publicId;
  final String? nombreArchivo;
  final String? mimeType;
  final String? contenidoTexto;
  final String? transcripcionAudio;
  final String? resultadoAnalisis;
  final int orden;
  final bool activo;
  final DateTime fechaSubida;

  EvidenciaSolicitudModel({
    required this.id,
    required this.solicitudId,
    required this.tipo,
    this.urlArchivo,
    this.publicId,
    this.nombreArchivo,
    this.mimeType,
    this.contenidoTexto,
    this.transcripcionAudio,
    this.resultadoAnalisis,
    required this.orden,
    required this.activo,
    required this.fechaSubida,
  });

  factory EvidenciaSolicitudModel.fromJson(Map<String, dynamic> json) {
    return EvidenciaSolicitudModel(
      id: json['id'],
      solicitudId: json['solicitud_id'],
      tipo: json['tipo'],
      urlArchivo: json['url_archivo'],
      publicId: json['public_id'],
      nombreArchivo: json['nombre_archivo'],
      mimeType: json['mime_type'],
      contenidoTexto: json['contenido_texto'],
      transcripcionAudio: json['transcripcion_audio'],
      resultadoAnalisis: json['resultado_analisis'],
      orden: json['orden'] ?? 1,
      activo: json['activo'] ?? true,
      fechaSubida: DateTime.parse(json['fecha_subida']),
    );
  }
}