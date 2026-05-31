import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:vialassist_app/features/solicitudes/data/models/solicitud_model.dart';
import 'package:vialassist_app/features/solicitudes/providers/solicitud_realtime_provider.dart';

class ClienteSolicitudResumenPanel extends StatelessWidget {
  final SolicitudModel? solicitud;
  final int totalSolicitudes;
  final VoidCallback? onSeleccionarSolicitud;
  final VoidCallback? onVerDetalle;

  const ClienteSolicitudResumenPanel({
    super.key,
    required this.solicitud,
    required this.totalSolicitudes,
    this.onSeleccionarSolicitud,
    this.onVerDetalle,
  });

  String _prettyText(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map((e) => e.isEmpty ? e : '${e[0].toUpperCase()}${e.substring(1)}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    if (solicitud == null) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Text(
          'Selecciona una solicitud para ver su detalle.',
          textAlign: TextAlign.center,
        ),
      );
    }

    final realtime = context.watch<SolicitudRealtimeProvider>();

    final bool esMismaSolicitud = realtime.solicitudId == solicitud!.id;

    final String estadoSolicitud = esMismaSolicitud
        ? (realtime.estadoSolicitud ?? solicitud!.estado)
        : solicitud!.estado;

    final String? estadoTecnico = esMismaSolicitud
        ? realtime.estadoTecnico
        : null;

    final String? ultimoMensaje = esMismaSolicitud
        ? realtime.ultimoMensaje
        : null;

    final bool conectado = esMismaSolicitud && realtime.conectado;
    final bool conectando = esMismaSolicitud && realtime.conectando;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Detalle de la solicitud',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _SocketBadge(
                conectado: conectado,
                conectando: conectando,
              ),
              if (totalSolicitudes > 1)
                TextButton.icon(
                  onPressed: onSeleccionarSolicitud,
                  icon: const Icon(Icons.swap_horiz, color: Colors.black),
                  label: const Text(
                    'Cambiar',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          _item('Solicitud', '#${solicitud!.id}'),

          _item(
            'Estado solicitud',
            _prettyText(estadoSolicitud),
          ),

          if (estadoTecnico != null && estadoTecnico.isNotEmpty)
            _item(
              'Estado técnico',
              _prettyText(estadoTecnico),
            ),

          if ((ultimoMensaje ?? '').isNotEmpty)
            _item(
              'Actualización',
              ultimoMensaje!,
            ),

          if ((solicitud!.tipoProblemaReportado ?? '').isNotEmpty)
            _item(
              'Problema',
              _prettyText(solicitud!.tipoProblemaReportado!),
            ),

          if ((solicitud!.prioridad ?? '').isNotEmpty)
            _item(
              'Prioridad',
              _prettyText(solicitud!.prioridad!),
            ),

          if (solicitud!.tiempoEstimadoMin != null)
            _item(
              'Tiempo estimado',
              '${solicitud!.tiempoEstimadoMin} min',
            ),

          if ((solicitud!.direccionReferencia ?? '').isNotEmpty)
            _item(
              'Referencia',
              solicitud!.direccionReferencia!,
            ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onVerDetalle,
              icon: const Icon(Icons.remove_red_eye_outlined),
              label: const Text('Ver detalle completo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocketBadge extends StatelessWidget {
  final bool conectado;
  final bool conectando;

  const _SocketBadge({
    required this.conectado,
    required this.conectando,
  });

  @override
  Widget build(BuildContext context) {
    final String text;
    final Color color;
    final IconData icon;

    if (conectando) {
      text = 'Conectando';
      color = Colors.orange;
      icon = Icons.sync;
    } else if (conectado) {
      text = 'En vivo';
      color = Colors.green;
      icon = Icons.circle;
    } else {
      text = 'Offline';
      color = Colors.grey;
      icon = Icons.circle_outlined;
    }

    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withOpacity(0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 10,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}