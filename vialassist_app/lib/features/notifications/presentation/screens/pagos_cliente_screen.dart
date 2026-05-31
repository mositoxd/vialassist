import 'package:flutter/material.dart';
import 'package:vialassist_app/features/notifications/data/models/pago_resumen_model.dart';
import 'package:vialassist_app/features/notifications/data/models/pago_transaccion_model.dart';
import 'package:vialassist_app/features/notifications/data/services/pagos_service.dart';

class ClienteTransaccionesScreen extends StatefulWidget {
  const ClienteTransaccionesScreen({super.key});

  @override
  State<ClienteTransaccionesScreen> createState() =>
      _ClienteTransaccionesScreenState();
}

class _ClienteTransaccionesScreenState
    extends State<ClienteTransaccionesScreen> {
  final PagosService _service = PagosService();

  bool _loading = true;
  PagoResumenModel? _resumen;
  List<PagoTransaccionModel> _transacciones = [];

  @override
  void initState() {
    super.initState();
    _cargarTransacciones();
  }

  Future<void> _cargarTransacciones() async {
    setState(() => _loading = true);

    try {
      final resumen = await _service.obtenerMiResumenCliente();
      final transacciones = await _service.obtenerMisTransaccionesCliente(
        tipo: 'pago',
        estado: 'exitoso',
      );

      if (!mounted) return;

      setState(() {
        _resumen = resumen;
        _transacciones = transacciones;
      });
    } catch (_) {
      _showError('Error cargando transacciones');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatFecha(DateTime? fecha) {
    if (fecha == null) return 'Sin fecha';

    final day = fecha.day.toString().padLeft(2, '0');
    final month = fecha.month.toString().padLeft(2, '0');
    final year = fecha.year.toString();

    return '$day/$month/$year';
  }

  Color _colorByEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'exitoso':
      case 'pagado':
        return Colors.green;
      case 'pendiente':
        return Colors.orange;
      case 'fallido':
      case 'rechazado':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              resumen: _resumen,
              onBack: () => Navigator.pop(context),
              onRefresh: _cargarTransacciones,
            ),
            Expanded(
              child: _loading
                  ? const _LoadingState()
                  : _transacciones.isEmpty
                      ? _EmptyState(onRefresh: _cargarTransacciones)
                      : RefreshIndicator(
                          onRefresh: _cargarTransacciones,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(14, 6, 14, 18),
                            itemCount: _transacciones.length,
                            itemBuilder: (_, index) {
                              final item = _transacciones[index];

                              return _TransaccionItem(
                                transaccion: item,
                                fechaTexto: _formatFecha(
                                  item.fechaConfirmacion ?? item.fechaReporte,
                                ),
                                color: _colorByEstado(item.estado),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final PagoResumenModel? resumen;
  final VoidCallback onBack;
  final Future<void> Function() onRefresh;

  const _Header({
    required this.resumen,
    required this.onBack,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final total = resumen?.totalPagado ?? 0;
    final moneda = resumen?.moneda ?? 'BOB';
    final cantidad = resumen?.cantidadTransacciones ?? 0;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(10, 12, 16, 16),
      child: Column(
        children: [
          Row(
            children: [
              CupertinoBackButtonLike(onTap: onBack),
              const SizedBox(width: 4),
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.payments_outlined,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mis transacciones',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Historial de pagos realizados',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh_rounded),
                color: const Color(0xFF111827),
                tooltip: 'Actualizar',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.green.shade600,
                  Colors.green.shade800,
                ],
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white,
                  size: 32,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total pagado',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${total.toStringAsFixed(2)} $moneda',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$cantidad pagos',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CupertinoBackButtonLike extends StatelessWidget {
  final VoidCallback onTap;

  const CupertinoBackButtonLike({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      splashRadius: 22,
      icon: const Icon(
        Icons.arrow_back_ios_new_rounded,
        color: Color(0xFF111827),
        size: 21,
      ),
    );
  }
}

class _TransaccionItem extends StatelessWidget {
  final PagoTransaccionModel transaccion;
  final String fechaTexto;
  final Color color;

  const _TransaccionItem({
    required this.transaccion,
    required this.fechaTexto,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final titulo = transaccion.tituloSolicitud?.trim().isNotEmpty == true
        ? transaccion.tituloSolicitud!
        : 'Pago de solicitud #${transaccion.solicitudId}';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withOpacity(0.13),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        titulo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      fechaTexto,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  'Método: ${transaccion.metodoPago ?? 'No especificado'}',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 13.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Text(
                      '${transaccion.monto.toStringAsFixed(2)} ${transaccion.moneda}',
                      style: const TextStyle(
                        color: Color(0xFF111827),
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        transaccion.estado.toUpperCase(),
                        style: TextStyle(
                          color: color,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
                if ((transaccion.referenciaExterna ?? '').isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Text(
                    'Ref: ${transaccion.referenciaExterna}',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        color: Colors.green,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const _EmptyState({
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.58,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    color: Colors.grey.shade400,
                    size: 70,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'No tienes transacciones',
                    style: TextStyle(
                      color: Color(0xFF111827),
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Cuando realices pagos aparecerán aquí.',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13.5,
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