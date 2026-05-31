import 'solicitud_evidencia_local_model.dart';

class SolicitudCreateRequestModel {
  final int vehiculoId;
  final String? titulo;
  final String? descripcion;
  final double latitud;
  final double longitud;
  final String? direccionReferencia;
  final String? tipoProblemaReportado;
  final String? nivelUrgenciaReportado;
  final String? textoAdicional;
  final List<SolicitudEvidenciaLocalModel> imagenes;
  final List<SolicitudEvidenciaLocalModel> audios;

  SolicitudCreateRequestModel({
    required this.vehiculoId,
    this.titulo,
    this.descripcion,
    required this.latitud,
    required this.longitud,
    this.direccionReferencia,
    this.tipoProblemaReportado,
    this.nivelUrgenciaReportado,
    this.textoAdicional,
    this.imagenes = const [],
    this.audios = const [],
  });

  Map<String, String> toFields() {
    return {
      'vehiculo_id': vehiculoId.toString(),
      'titulo': titulo ?? '',
      'descripcion': descripcion ?? '',
      'latitud': latitud.toString(),
      'longitud': longitud.toString(),
      'direccion_referencia': direccionReferencia ?? '',
      'tipo_problema_reportado': tipoProblemaReportado ?? '',
      'nivel_urgencia_reportado': nivelUrgenciaReportado ?? '',
      'texto_adicional': textoAdicional ?? '',
    };
  }
}