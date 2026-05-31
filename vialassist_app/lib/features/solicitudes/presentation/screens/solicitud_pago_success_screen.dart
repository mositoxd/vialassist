import 'package:flutter/material.dart';
import 'package:vialassist_app/shared/widgets/app_shell.dart';

class SolicitudPagoSuccessScreen extends StatelessWidget {
  final bool esTarjeta;
  final int solicitudId;
  final double monto;
  final String metodoPago;
  final String estado;
  final String? referencia;

  const SolicitudPagoSuccessScreen({
    super.key,
    required this.esTarjeta,
    required this.solicitudId,
    required this.monto,
    required this.metodoPago,
    required this.estado,
    this.referencia,
  });

  String get _titulo =>
      esTarjeta ? 'Pago realizado con éxito' : 'Pago enviado correctamente';

  String get _mensaje {
    if (esTarjeta) {
      return 'Gracias por confiar en GruaNow. Tu pago fue confirmado correctamente y '
          'recibirás la factura o comprobante en tu correo electrónico.';
    }

    return 'Tu pago fue registrado correctamente. En breve recibirás la factura '
        'o comprobante en tu correo electrónico, junto con cualquier actualización relevante del servicio.';
  }

  IconData get _icono =>
      esTarjeta ? Icons.check_circle : Icons.verified_outlined;

  Color get _iconColor => esTarjeta ? Colors.green : Colors.orange;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: Colors.black12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _icono,
                        size: 82,
                        color: _iconColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _titulo,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _mensaje,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Detalle básico del pago',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildRow('Solicitud', '#$solicitudId'),
                      _buildRow('Método', metodoPago),
                      _buildRow('Estado', estado),
                      _buildRow('Monto', 'Bs ${monto.toStringAsFixed(2)}'),
                      if ((referencia ?? '').trim().isNotEmpty)
                        _buildRow('Referencia', referencia!.trim()),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Row(
                        children: [
                          Icon(
                            Icons.local_shipping_outlined,
                            color: Colors.black,
                            size: 22,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Sobre GruaNow',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 14),
                      Text(
                        'GruaNow te acompaña en el proceso de asistencia vehicular, '
                        'manteniéndote informado sobre tu solicitud, el estado del servicio '
                        'y los pagos realizados.',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Recibirás la factura o comprobante por correo si tu cuenta tiene un email válido registrado.',
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
  MaterialPageRoute(
    builder: (_) => const AppShell(initialIndex: 0),
  ),
  (route) => false,
);
                    },
                    icon: const Icon(Icons.home_outlined),
                    label: const Text(
                      'Ir al inicio',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}