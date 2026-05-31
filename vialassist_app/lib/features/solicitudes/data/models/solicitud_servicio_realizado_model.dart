import 'solicitud_material_utilizado_model.dart';
import 'solicitud_cobro_model.dart';

class SolicitudServicioRealizadoModel {
  final int id;
  final int solicitudId;
  final int? tecnicoId;
  final String descripcionTrabajo;
  final String? diagnostico;
  final String? recomendaciones;
  final String? observaciones;
  final bool requierePago;
  final double costoManoObra;
  final double totalMateriales;
  final double totalReferencial;
  final String? fechaRegistro;
  final String? fechaActualizacion;
  final List<SolicitudMaterialUtilizadoModel> materiales;
  final SolicitudCobroModel? cobro;

  SolicitudServicioRealizadoModel({
    required this.id,
    required this.solicitudId,
    this.tecnicoId,
    required this.descripcionTrabajo,
    this.diagnostico,
    this.recomendaciones,
    this.observaciones,
    required this.requierePago,
    required this.costoManoObra,
    required this.totalMateriales,
    required this.totalReferencial,
    this.fechaRegistro,
    this.fechaActualizacion,
    required this.materiales,
    this.cobro,
  });

  factory SolicitudServicioRealizadoModel.fromJson(Map<String, dynamic> json) {
    return SolicitudServicioRealizadoModel(
      id: json['id'] ?? 0,
      solicitudId: json['solicitud_id'] ?? 0,
      tecnicoId: json['tecnico_id'],
      descripcionTrabajo: json['descripcion_trabajo'] ?? '',
      diagnostico: json['diagnostico'],
      recomendaciones: json['recomendaciones'],
      observaciones: json['observaciones'],
      requierePago: json['requiere_pago'] ?? true,
      costoManoObra: (json['costo_mano_obra'] ?? 0).toDouble(),
      totalMateriales: (json['total_materiales'] ?? 0).toDouble(),
      totalReferencial: (json['total_referencial'] ?? 0).toDouble(),
      fechaRegistro: json['fecha_registro'],
      fechaActualizacion: json['fecha_actualizacion'],
      materiales: (json['materiales'] as List<dynamic>? ?? [])
          .map((e) => SolicitudMaterialUtilizadoModel.fromJson(e))
          .toList(),
      cobro: json['cobro'] != null
          ? SolicitudCobroModel.fromJson(json['cobro'])
          : null,
    );
  }
}