import 'package:vialassist_app/features/solicitudes/data/models/solicitud_material_utilizado_model.dart';

import 'evidencia_solicitud_model.dart';
import 'historial_solicitud_model.dart';
import 'candidata_model.dart';
import 'asignacion_model.dart';
import 'metrica_model.dart';
import 'asignacion_tecnico_model.dart';
import 'solicitud_servicio_realizado_model.dart';
import 'solicitud_cobro_model.dart';

class SolicitudModel {
  final int id;
  final int clienteId;
  final int vehiculoId;
  final int? tallerId;
  final int? tecnicoId;

  final String? titulo;
  final String? descripcion;

  final double latitud;
  final double longitud;

  final String? direccionReferencia;

  final String? tipoProblemaReportado;
  final String? nivelUrgenciaReportado;

  final String? clasificacionIa;
  final String? prioridad;
  final String? resumenIa;

  final String estado;
  final String estadoAsignacion;

  final int? tiempoEstimadoMin;
  final String? observacionesTaller;

  final bool activo;

  final DateTime fechaReporte;
  final DateTime? fechaAsignacion;
  final DateTime? fechaCierre;
  final DateTime fechaActualizacion;

  final List<EvidenciaSolicitudModel> evidencias;
  final List<HistorialSolicitudModel> historial;
  final List<SolicitudCandidataModel> candidatas;
  final SolicitudAsignacionModel? asignacion;
  final SolicitudAsignacionTecnicoModel? asignacionTecnico;
  final SolicitudMetricaModel? metricas;

  // 🔧 NUEVO
  final SolicitudServicioRealizadoModel? servicioRealizado;
  final SolicitudCobroModel? cobro;

  SolicitudModel({
    required this.id,
    required this.clienteId,
    required this.vehiculoId,
    this.tallerId,
    this.tecnicoId,
    this.titulo,
    this.descripcion,
    required this.latitud,
    required this.longitud,
    this.direccionReferencia,
    this.tipoProblemaReportado,
    this.nivelUrgenciaReportado,
    this.clasificacionIa,
    this.prioridad,
    this.resumenIa,
    required this.estado,
    required this.estadoAsignacion,
    this.tiempoEstimadoMin,
    this.observacionesTaller,
    required this.activo,
    required this.fechaReporte,
    this.fechaAsignacion,
    this.fechaCierre,
    required this.fechaActualizacion,
    required this.evidencias,
    required this.historial,
    required this.candidatas,
    this.asignacion,
    this.asignacionTecnico,
    this.metricas,
    this.servicioRealizado,
    this.cobro,
  });

  factory SolicitudModel.fromJson(Map<String, dynamic> json) {
    return SolicitudModel(
      id: json['id'],
      clienteId: json['cliente_id'],
      vehiculoId: json['vehiculo_id'],
      tallerId: json['taller_id'],
      tecnicoId: json['tecnico_id'],
      titulo: json['titulo'],
      descripcion: json['descripcion'],
      latitud: (json['latitud'] as num).toDouble(),
      longitud: (json['longitud'] as num).toDouble(),
      direccionReferencia: json['direccion_referencia'],
      tipoProblemaReportado: json['tipo_problema_reportado'],
      nivelUrgenciaReportado: json['nivel_urgencia_reportado'],
      clasificacionIa: json['clasificacion_ia'],
      prioridad: json['prioridad'],
      resumenIa: json['resumen_ia'],
      estado: json['estado'],
      estadoAsignacion: json['estado_asignacion'] ?? 'buscando',
      tiempoEstimadoMin: json['tiempo_estimado_min'],
      observacionesTaller: json['observaciones_taller'],
      activo: json['activo'] ?? true,
      fechaReporte: DateTime.parse(json['fecha_reporte']),
      fechaAsignacion: json['fecha_asignacion'] != null
          ? DateTime.parse(json['fecha_asignacion'])
          : null,
      fechaCierre: json['fecha_cierre'] != null
          ? DateTime.parse(json['fecha_cierre'])
          : null,
      fechaActualizacion: DateTime.parse(json['fecha_actualizacion']),
      evidencias: (json['evidencias'] as List? ?? [])
          .map((e) => EvidenciaSolicitudModel.fromJson(e))
          .toList(),
      historial: (json['historial'] as List? ?? [])
          .map((e) => HistorialSolicitudModel.fromJson(e))
          .toList(),
      candidatas: (json['candidatas'] as List? ?? [])
          .map((e) => SolicitudCandidataModel.fromJson(e))
          .toList(),
      asignacion: json['asignacion'] != null
          ? SolicitudAsignacionModel.fromJson(json['asignacion'])
          : null,
      asignacionTecnico: json['asignacion_tecnico'] != null
          ? SolicitudAsignacionTecnicoModel.fromJson(json['asignacion_tecnico'])
          : null,
      metricas: json['metricas'] != null
          ? SolicitudMetricaModel.fromJson(json['metricas'])
          : null,

      // 🔧 NUEVO
      servicioRealizado: json['servicio_realizado'] != null
          ? SolicitudServicioRealizadoModel.fromJson(json['servicio_realizado'])
          : null,
      cobro: json['cobro'] != null
          ? SolicitudCobroModel.fromJson(json['cobro'])
          : null,
    );
  }

  bool get tieneTecnicoAsignado =>
      asignacionTecnico != null && asignacionTecnico!.activo;

  bool get esperandoAsignacionTecnico =>
      estadoAsignacion.toLowerCase() == 'asignada' && !tieneTecnicoAsignado;

  // 🔧 NUEVOS HELPERS
  bool get tieneServicioRealizado => servicioRealizado != null;

  bool get tieneCobro => cobro != null || servicioRealizado?.cobro != null;

  List<SolicitudMaterialUtilizadoModel> get materialesServicio =>
      servicioRealizado?.materiales ?? [];

  SolicitudCobroModel? get cobroFinal =>
      cobro ?? servicioRealizado?.cobro;
}