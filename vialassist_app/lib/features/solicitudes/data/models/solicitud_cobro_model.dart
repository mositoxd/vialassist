class SolicitudCobroModel {
  final int id;
  final int solicitudId;
  final int? servicioId;
  final int? metodoPagoId;
  final double subtotal;
  final double descuento;
  final double recargo;
  final double total;
  final String moneda;
  final String? metodoPago;
  final String estadoPago;
  final String? detalleCobro;
  final String? referenciaPago;
  final String? comprobanteUrl;
  final DateTime fechaGeneracion;
  final DateTime? fechaPago;
  final DateTime fechaActualizacion;

  SolicitudCobroModel({
    required this.id,
    required this.solicitudId,
    this.servicioId,
    this.metodoPagoId,
    required this.subtotal,
    required this.descuento,
    required this.recargo,
    required this.total,
    required this.moneda,
    this.metodoPago,
    required this.estadoPago,
    this.detalleCobro,
    this.referenciaPago,
    this.comprobanteUrl,
    required this.fechaGeneracion,
    this.fechaPago,
    required this.fechaActualizacion,
  });

  factory SolicitudCobroModel.fromJson(Map<String, dynamic> json) {
    return SolicitudCobroModel(
      id: json['id'],
      solicitudId: json['solicitud_id'],
      servicioId: json['servicio_id'],
      metodoPagoId: json['metodo_pago_id'],
      subtotal: (json['subtotal'] as num).toDouble(),
      descuento: (json['descuento'] as num).toDouble(),
      recargo: (json['recargo'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      moneda: json['moneda'],
      metodoPago: json['metodo_pago'],
      estadoPago: json['estado_pago'],
      detalleCobro: json['detalle_cobro'],
      referenciaPago: json['referencia_pago'],
      comprobanteUrl: json['comprobante_url'],
      fechaGeneracion: DateTime.parse(json['fecha_generacion']),
      fechaPago: json['fecha_pago'] != null
          ? DateTime.parse(json['fecha_pago'])
          : null,
      fechaActualizacion: DateTime.parse(json['fecha_actualizacion']),
    );
  }
}