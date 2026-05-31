import 'package:flutter/material.dart';

import '../../data/models/solicitud_model.dart';
import '../../data/models/solicitud_servicio_realizado_model.dart';
import '../../data/models/solicitud_material_utilizado_model.dart';
import '../../data/models/solicitud_cobro_model.dart';
import '../screens/solicitud_pago_screen.dart';

class SolicitudServicioDetalleModal extends StatelessWidget {
  final SolicitudModel solicitud;

  const SolicitudServicioDetalleModal({
    super.key,
    required this.solicitud,
  });

  SolicitudServicioRealizadoModel? get servicio => solicitud.servicioRealizado;
  List<SolicitudMaterialUtilizadoModel> get materiales =>
      solicitud.materialesServicio;
  SolicitudCobroModel? get cobro => solicitud.cobroFinal;

  String _money(double value) => value.toStringAsFixed(2);

  String _pretty(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map((e) => e.isEmpty ? e : '${e[0].toUpperCase()}${e.substring(1)}')
        .join(' ');
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '—';
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$d/$m/$y $h:$min';
  }

  bool get _pagoPendiente =>
      cobro != null && cobro!.estadoPago.toLowerCase() == 'pendiente';

  bool get _pagoPagado =>
      cobro != null && cobro!.estadoPago.toLowerCase() == 'pagado';

  Color _paymentStatusColor(String? estado) {
    switch ((estado ?? '').toLowerCase()) {
      case 'pagado':
        return Colors.green;
      case 'pendiente':
        return Colors.orange;
      case 'rechazado':
        return Colors.redAccent;
      case 'anulado':
        return Colors.grey;
      default:
        return Colors.black54;
    }
  }

  Color _paymentStatusSoftBg(String? estado) {
    switch ((estado ?? '').toLowerCase()) {
      case 'pagado':
        return const Color(0xFFE8F7EC);
      case 'pendiente':
        return const Color(0xFFFFF4DB);
      case 'rechazado':
        return const Color(0xFFFFE5E5);
      case 'anulado':
        return const Color(0xFFF1F3F5);
      default:
        return const Color(0xFFF1F3F5);
    }
  }

  IconData _paymentStatusIcon(String? estado) {
    switch ((estado ?? '').toLowerCase()) {
      case 'pagado':
        return Icons.check_circle;
      case 'pendiente':
        return Icons.schedule;
      case 'rechazado':
        return Icons.cancel;
      case 'anulado':
        return Icons.block;
      default:
        return Icons.info_outline;
    }
  }

  Widget _sectionTitle(String title, {IconData? icon}) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: Colors.black87, size: 20),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoTile({
    required String label,
    required String value,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: Colors.black54),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? '—' : value,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.black12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _materialCard(SolicitudMaterialUtilizadoModel material) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined,
                  color: Colors.black87, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  material.nombreMaterial,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Bs ${_money(material.subtotal)}',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if ((material.descripcion ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              material.descripcion!.trim(),
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _miniChip('Cantidad: ${material.cantidad}'),
              _miniChip('Unidad: ${material.unidad ?? '—'}'),
              _miniChip('P/U: Bs ${_money(material.precioUnitario)}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _rowAmount(String label, String value, {bool isTotal = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: isTotal ? Colors.black : Colors.black54,
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? Colors.black : Colors.black87,
            fontSize: isTotal ? 17 : 14,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _paymentBadge() {
    final estado = cobro?.estadoPago ?? 'sin_estado';
    final color = _paymentStatusColor(estado);
    final bg = _paymentStatusSoftBg(estado);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_paymentStatusIcon(estado), size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            _pretty(estado),
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicioSection() {
    if (servicio == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black12),
        ),
        child: const Text(
          'Aún no existe un servicio realizado registrado para esta solicitud.',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 14,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Servicio realizado', icon: Icons.build_circle_outlined),
        const SizedBox(height: 14),
        _infoTile(
          label: 'Descripción del trabajo',
          value: servicio!.descripcionTrabajo,
          icon: Icons.description_outlined,
        ),
        const SizedBox(height: 10),
        _infoTile(
          label: 'Diagnóstico',
          value: servicio!.diagnostico ?? '—',
          icon: Icons.medical_information_outlined,
        ),
        const SizedBox(height: 10),
        _infoTile(
          label: 'Recomendaciones',
          value: servicio!.recomendaciones ?? '—',
          icon: Icons.tips_and_updates_outlined,
        ),
        const SizedBox(height: 10),
        _infoTile(
          label: 'Observaciones',
          value: servicio!.observaciones ?? '—',
          icon: Icons.notes_outlined,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _infoTile(
                label: 'Requiere pago',
                value: servicio!.requierePago ? 'Sí' : 'No',
                icon: Icons.payments_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _infoTile(
                label: 'Mano de obra',
                value: 'Bs ${_money(servicio!.costoManoObra)}',
                icon: Icons.handyman_outlined,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMaterialesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Materiales utilizados', icon: Icons.inventory_outlined),
        const SizedBox(height: 14),
        if (materiales.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.black12),
            ),
            child: const Text(
              'No se registraron materiales utilizados.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          )
        else
          ...materiales.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _materialCard(m),
            ),
          ),
      ],
    );
  }

  Widget _buildCobroSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Solicitud de cobro', icon: Icons.receipt_long_outlined),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.black12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: cobro == null
              ? const Text(
                  'Aún no existe cobro generado para esta solicitud.',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _paymentBadge(),
                    ),
                    const SizedBox(height: 16),
                    _rowAmount('Subtotal', 'Bs ${_money(cobro!.subtotal)}'),
                    const SizedBox(height: 10),
                    _rowAmount('Descuento', 'Bs ${_money(cobro!.descuento)}'),
                    const SizedBox(height: 10),
                    _rowAmount('Recargo', 'Bs ${_money(cobro!.recargo)}'),
                    const Divider(height: 24),
                    _rowAmount(
                      'Total',
                      'Bs ${_money(cobro!.total)}',
                      isTotal: true,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _infoTile(
                            label: 'Estado de pago',
                            value: _pretty(cobro!.estadoPago),
                            icon: _paymentStatusIcon(cobro!.estadoPago),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _infoTile(
                            label: 'Moneda',
                            value: cobro!.moneda,
                            icon: Icons.attach_money_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _infoTile(
                      label: 'Método de pago',
                      value: cobro!.metodoPago ?? 'No especificado',
                      icon: Icons.credit_card_outlined,
                    ),
                    const SizedBox(height: 10),
                    _infoTile(
                      label: 'Detalle de cobro',
                      value: cobro!.detalleCobro ?? '—',
                      icon: Icons.receipt_outlined,
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _goToPagar(BuildContext context) async {
    if (cobro == null) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SolicitudPagoScreen(solicitud: solicitud),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 760),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 14, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Detalle del servicio',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.black54),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoTile(
                      label: 'Solicitud',
                      value: '#${solicitud.id}',
                      icon: Icons.confirmation_number_outlined,
                    ),
                    const SizedBox(height: 10),
                    _infoTile(
                      label: 'Estado general',
                      value: _pretty(solicitud.estado),
                      icon: Icons.info_outline,
                    ),
                    const SizedBox(height: 10),
                    _infoTile(
                      label: 'Fecha de actualización',
                      value: _formatDate(solicitud.fechaActualizacion),
                      icon: Icons.schedule_outlined,
                    ),
                    const SizedBox(height: 18),
                    _buildServicioSection(),
                    const SizedBox(height: 22),
                    _buildMaterialesSection(),
                    const SizedBox(height: 22),
                    _buildCobroSection(),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Row(
                children: [
                  if (_pagoPendiente) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                        label: const Text('Cerrar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.black,
                          side: const BorderSide(color: Colors.black12),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () => _goToPagar(context),
                        icon: const Icon(Icons.payments_outlined),
                        label: const Text('Ir a pagar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ] else
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(_pagoPagado ? Icons.check : Icons.close),
                        label: Text(_pagoPagado ? 'Cerrar' : 'Cerrar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}