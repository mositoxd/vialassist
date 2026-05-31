import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vialassist_app/features/solicitudes/data/models/solicitud_model.dart';

class TecnicoAsignacionActivaPanel extends StatelessWidget {
  final SolicitudModel solicitud;
  final bool visible;
  final VoidCallback onToggleVisible;
  final VoidCallback onVerDetalle;
  final VoidCallback onActualizarEstado;

  const TecnicoAsignacionActivaPanel({
    super.key,
    required this.solicitud,
    required this.visible,
    required this.onToggleVisible,
    required this.onVerDetalle,
    required this.onActualizarEstado,
  });

  String _formatEstado(String? estado) {
    if (estado == null || estado.isEmpty) return 'Sin estado';

    return estado
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  String _formatFecha(DateTime? fecha) {
    if (fecha == null) return '—';
    return DateFormat('dd/MM/yyyy HH:mm').format(fecha.toLocal());
  }

  Color _estadoColor(String? estado) {
    switch (estado) {
      case 'asignado':
        return Colors.blue;
      case 'en_camino':
        return Colors.orange;
      case 'llego_al_cliente':
        return Colors.deepOrange;
      case 'en_diagnostico':
        return Colors.purple;
      case 'en_reparacion':
        return Colors.amber.shade800;
      case 'finalizado':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _item(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 8),
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final asignacion = solicitud.asignacionTecnico;
    final estado = asignacion?.estado;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Asignación activa',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
              IconButton(
                onPressed: onToggleVisible,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF3F4F6),
                ),
                icon: Icon(
                  visible
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _estadoColor(estado).withOpacity(0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _formatEstado(estado),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _estadoColor(estado),
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: visible
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Column(
              children: [
                const SizedBox(height: 16),
                _item(
                  Icons.confirmation_number_outlined,
                  'Solicitud',
                  '#${solicitud.id}',
                ),
                const SizedBox(height: 12),
                _item(
                  Icons.build_circle_outlined,
                  'Problema',
                  solicitud.tipoProblemaReportado ?? 'No especificado',
                ),
                const SizedBox(height: 12),
                _item(
                  Icons.priority_high,
                  'Urgencia',
                  solicitud.nivelUrgenciaReportado ?? 'No especificada',
                ),
                const SizedBox(height: 12),
                _item(
                  Icons.location_on_outlined,
                  'Dirección',
                  solicitud.direccionReferencia ?? 'No registrada',
                ),
                const SizedBox(height: 12),
                _item(
                  Icons.schedule_outlined,
                  'Asignado',
                  _formatFecha(asignacion?.fechaAsignacion),
                ),
                const SizedBox(height: 12),
                _item(
                  Icons.timer_outlined,
                  'Tiempo estimado',
                  asignacion?.tiempoEstimadoMin != null
                      ? '${asignacion!.tiempoEstimadoMin} min'
                      : '—',
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onVerDetalle,
                        icon: const Icon(Icons.visibility_outlined),
                        label: const Text('Ver detalle'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.black,
                          side: BorderSide(
                            color: Colors.black.withOpacity(0.10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onActualizarEstado,
                        icon: const Icon(Icons.sync_alt_rounded),
                        label: const Text('Actualizar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            secondChild: const SizedBox(height: 8),
          ),
        ],
      ),
    );
  }
}