import 'dart:io';

class RegistrarPagoRequestModel {
  final int metodoPagoId;
  final String? referenciaPago;
  final String? observacion;
  final File? comprobante;

  RegistrarPagoRequestModel({
    required this.metodoPagoId,
    this.referenciaPago,
    this.observacion,
    this.comprobante,
  });

  Map<String, String> toFields() {
    return {
      'metodo_pago_id': metodoPagoId.toString(),
      if (referenciaPago != null && referenciaPago!.trim().isNotEmpty)
        'referencia_pago': referenciaPago!.trim(),
      if (observacion != null && observacion!.trim().isNotEmpty)
        'observacion': observacion!.trim(),
    };
  }
}