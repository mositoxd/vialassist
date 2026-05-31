import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../data/models/metodo_pago_model.dart';
import '../../data/models/registrar_pago_request_model.dart';
import '../../data/models/solicitud_cobro_model.dart';
import '../../data/models/solicitud_model.dart';
import '../../data/services/solicitud_service.dart';
import '../../data/services/stripe_payment_service.dart';
import '../widgets/pago_comprobante_picker_widget.dart';
import 'solicitud_pago_success_screen.dart';

class SolicitudPagoScreen extends StatefulWidget {
  final SolicitudModel solicitud;

  const SolicitudPagoScreen({
    super.key,
    required this.solicitud,
  });

  @override
  State<SolicitudPagoScreen> createState() => _SolicitudPagoScreenState();
}

class _SolicitudPagoScreenState extends State<SolicitudPagoScreen> {
  final SolicitudService _solicitudService = SolicitudService();
  final StripePaymentService _stripePaymentService = StripePaymentService();

  final TextEditingController _referenciaController = TextEditingController();
  final TextEditingController _observacionController = TextEditingController();

  bool _loading = true;
  bool _saving = false;

  SolicitudCobroModel? _cobro;
  List<MetodoPagoModel> _metodos = [];
  MetodoPagoModel? _metodoSeleccionado;
  File? _comprobanteFile;

  String? _lastPaymentIntentId;
  String? _stripeReference;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _referenciaController.dispose();
    _observacionController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final cobro = widget.solicitud.cobroFinal;
      final metodos = await _solicitudService.getMetodosPagoDisponibles();

      MetodoPagoModel? metodoInicial;
      if (cobro?.metodoPagoId != null) {
        for (final metodo in metodos) {
          if (metodo.id == cobro!.metodoPagoId) {
            metodoInicial = metodo;
            break;
          }
        }
      }

      if (!mounted) return;

      setState(() {
        _cobro = cobro;
        _metodos = metodos;
        _metodoSeleccionado = metodoInicial;
        _referenciaController.text = cobro?.referenciaPago ?? '';
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar datos de pago: $e')),
      );
    }
  }

  bool get _estaPagado =>
      _cobro != null && _cobro!.estadoPago.toLowerCase() == 'pagado';

  bool _esTarjeta(MetodoPagoModel tipo) {
    return tipo.codigo.trim().toLowerCase() == 'tarjeta';
  }

  bool _requiereComprobante(MetodoPagoModel tipo) {
    final codigo = tipo.codigo.trim().toLowerCase();
    return codigo == 'qr';
  }

  String _money(double value) => value.toStringAsFixed(2);

  Future<void> _pagarConTarjeta() async {
    if (_cobro == null || _metodoSeleccionado == null) return;

    final currency = (dotenv.env['STRIPE_CURRENCY'] ?? 'usd').toLowerCase();

    final result = await _stripePaymentService.pagarConPaymentSheet(
      amount: _cobro!.total,
      currency: currency,
    );

    _lastPaymentIntentId = result.paymentIntentId;
    _stripeReference = result.paymentIntentId;
  }

  Future<void> _irResultadoPago({
    required bool esTarjeta,
    required SolicitudCobroModel cobro,
  }) async {
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SolicitudPagoSuccessScreen(
          esTarjeta: esTarjeta,
          solicitudId: widget.solicitud.id,
          monto: cobro.total,
          metodoPago: _metodoSeleccionado?.nombre ?? '-',
          estado: cobro.estadoPago,
          referencia: cobro.referenciaPago,
        ),
      ),
    );
  }

  Future<void> _registrarPago() async {
    if (_cobro == null) return;

    if (_metodoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un método de pago')),
      );
      return;
    }

    final tipo = _metodoSeleccionado!;

    if (_requiereComprobante(tipo) && _comprobanteFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes agregar el comprobante para pagos por QR'),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      if (_esTarjeta(tipo)) {
        await _pagarConTarjeta();
      }

      final request = RegistrarPagoRequestModel(
        metodoPagoId: tipo.id,
        referenciaPago: _esTarjeta(tipo)
            ? _stripeReference
            : (_referenciaController.text.trim().isEmpty
                ? null
                : _referenciaController.text.trim()),
        observacion: _observacionController.text.trim().isEmpty
            ? null
            : _observacionController.text.trim(),
        comprobante: _esTarjeta(tipo) ? null : _comprobanteFile,
      );

      final cobroActualizado = await _solicitudService.registrarPagoSolicitud(
        widget.solicitud.id,
        request,
      );

      if (!mounted) return;

      setState(() {
        _cobro = cobroActualizado;
        _saving = false;
      });

      await _irResultadoPago(
        esTarjeta: _esTarjeta(tipo),
        cobro: cobroActualizado,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error al procesar el pago: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Widget _headerBack() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.black12),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _labelValue(String label, String value, {bool strong = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.black54,
              fontSize: strong ? 15 : 14,
              fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.black,
            fontSize: strong ? 20 : 15,
            fontWeight: strong ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cobroActual = _cobro;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          _headerBack(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : cobroActual == null
                    ? const Center(child: Text('No existe cobro disponible'))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            const Text(
                              'Registrar pago',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                height: 1.05,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Solicitud #${widget.solicitud.id}',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 18),
                            _sectionCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Resumen del cobro',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _labelValue('Subtotal', 'Bs ${_money(cobroActual.subtotal)}'),
                                  const SizedBox(height: 12),
                                  _labelValue('Descuento', 'Bs ${_money(cobroActual.descuento)}'),
                                  const SizedBox(height: 12),
                                  _labelValue('Recargo', 'Bs ${_money(cobroActual.recargo)}'),
                                  const Divider(height: 28),
                                  _labelValue(
                                    'Total',
                                    'Bs ${_money(cobroActual.total)}',
                                    strong: true,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            _sectionCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Datos del pago',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  DropdownButtonFormField<MetodoPagoModel>(
                                    value: _metodoSeleccionado,
                                    decoration: InputDecoration(
                                      labelText: 'Método de pago',
                                      filled: true,
                                      fillColor: const Color(0xFFF8F9FA),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: const BorderSide(color: Colors.black12),
                                      ),
                                    ),
                                    items: _metodos.map((metodo) {
                                      return DropdownMenuItem(
                                        value: metodo,
                                        child: Text(metodo.nombre),
                                      );
                                    }).toList(),
                                    onChanged: _estaPagado
                                        ? null
                                        : (value) {
                                            setState(() {
                                              _metodoSeleccionado = value;
                                              _comprobanteFile = null;
                                              _lastPaymentIntentId = null;
                                              _stripeReference = null;
                                              _referenciaController.clear();
                                            });
                                          },
                                  ),
                                  const SizedBox(height: 14),
                                  TextField(
                                    controller: _referenciaController,
                                    enabled: !_estaPagado &&
                                        !(_metodoSeleccionado != null &&
                                            _esTarjeta(_metodoSeleccionado!)),
                                    decoration: InputDecoration(
                                      labelText: 'Referencia de pago (opcional)',
                                      filled: true,
                                      fillColor: const Color(0xFFF8F9FA),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: const BorderSide(color: Colors.black12),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  TextField(
                                    controller: _observacionController,
                                    enabled: !_estaPagado,
                                    maxLines: 3,
                                    decoration: InputDecoration(
                                      labelText: 'Observación (opcional)',
                                      filled: true,
                                      fillColor: const Color(0xFFF8F9FA),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: const BorderSide(color: Colors.black12),
                                      ),
                                    ),
                                  ),
                                  if (_metodoSeleccionado != null &&
                                      _requiereComprobante(_metodoSeleccionado!)) ...[
                                    const SizedBox(height: 16),
                                    PagoComprobantePickerWidget(
                                      onChanged: (file) {
                                        _comprobanteFile = file;
                                      },
                                      title: 'Agregar comprobante QR',
                                      subtitle: 'Sube una imagen menor a 1 MB',
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            if (_estaPagado)
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(Icons.check_circle_outline),
                                  label: const Text('Volver'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                ),
                              )
                            else
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _saving ? null : _registrarPago,
                                  icon: _saving
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Icon(
                                          _metodoSeleccionado != null &&
                                                  _esTarjeta(_metodoSeleccionado!)
                                              ? Icons.credit_card
                                              : Icons.payments_outlined,
                                        ),
                                  label: Text(
                                    _saving
                                        ? 'Procesando pago...'
                                        : (_metodoSeleccionado != null &&
                                                _esTarjeta(_metodoSeleccionado!)
                                            ? 'Pagar con tarjeta'
                                            : 'Registrar pago'),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor: Colors.black87,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}