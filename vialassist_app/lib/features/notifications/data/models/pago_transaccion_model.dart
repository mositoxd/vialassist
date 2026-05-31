class PagoTransaccionModel {
  final int id;
  final int cobroId;
  final int solicitudId;
  final int? metodoPagoId;

  final String tipo;
  final double monto;
  final String moneda;
  final String estado;

  final String? proveedor;
  final String? referenciaExterna;
  final String? mensajeRespuesta;
  final bool confirmada;

  final DateTime? fechaConfirmacion;

  final double totalCobro;
  final double comisionPlataforma;
  final double montoTaller;
  final String estadoPago;
  final String? metodoPago;
  final String? comprobanteUrl;

  final String? tituloSolicitud;
  final String? estadoSolicitud;
  final DateTime? fechaReporte;

  PagoTransaccionModel({
    required this.id,
    required this.cobroId,
    required this.solicitudId,
    this.metodoPagoId,
    required this.tipo,
    required this.monto,
    required this.moneda,
    required this.estado,
    this.proveedor,
    this.referenciaExterna,
    this.mensajeRespuesta,
    required this.confirmada,
    this.fechaConfirmacion,
    required this.totalCobro,
    required this.comisionPlataforma,
    required this.montoTaller,
    required this.estadoPago,
    this.metodoPago,
    this.comprobanteUrl,
    this.tituloSolicitud,
    this.estadoSolicitud,
    this.fechaReporte,
  });

  factory PagoTransaccionModel.fromJson(Map<String, dynamic> json) {
    return PagoTransaccionModel(
      id: json['id'],
      cobroId: json['cobro_id'],
      solicitudId: json['solicitud_id'],
      metodoPagoId: json['metodo_pago_id'],
      tipo: json['tipo'] ?? '',
      monto: (json['monto'] ?? 0).toDouble(),
      moneda: json['moneda'] ?? 'BOB',
      estado: json['estado'] ?? '',
      proveedor: json['proveedor'],
      referenciaExterna: json['referencia_externa'],
      mensajeRespuesta: json['mensaje_respuesta'],
      confirmada: json['confirmada'] ?? false,
      fechaConfirmacion: json['fecha_confirmacion'] != null
          ? DateTime.parse(json['fecha_confirmacion'])
          : null,
      totalCobro: (json['total_cobro'] ?? 0).toDouble(),
      comisionPlataforma: (json['comision_plataforma'] ?? 0).toDouble(),
      montoTaller: (json['monto_taller'] ?? 0).toDouble(),
      estadoPago: json['estado_pago'] ?? '',
      metodoPago: json['metodo_pago'],
      comprobanteUrl: json['comprobante_url'],
      tituloSolicitud: json['titulo_solicitud'],
      estadoSolicitud: json['estado_solicitud'],
      fechaReporte: json['fecha_reporte'] != null
          ? DateTime.parse(json['fecha_reporte'])
          : null,
    );
  }
}