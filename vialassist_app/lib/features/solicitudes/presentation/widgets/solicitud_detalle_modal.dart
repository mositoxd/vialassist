import 'package:flutter/material.dart';
import 'package:vialassist_app/features/solicitudes/presentation/widgets/audio_message_player_widget.dart';

import '../../data/models/evidencia_solicitud_model.dart';
import '../../data/models/historial_solicitud_model.dart';
import '../../data/models/solicitud_model.dart';
import '../../data/services/solicitud_service.dart';

class SolicitudDetalleModal extends StatefulWidget {
  final int solicitudId;

  const SolicitudDetalleModal({
    super.key,
    required this.solicitudId,
  });

  @override
  State<SolicitudDetalleModal> createState() => _SolicitudDetalleModalState();
}

class _SolicitudDetalleModalState extends State<SolicitudDetalleModal> {
  final SolicitudService _solicitudService = SolicitudService();

  bool _loading = true;
  String? _error;
  SolicitudModel? _solicitud;

  @override
  void initState() {
    super.initState();
    _loadDetalle();
  }

  Future<void> _loadDetalle() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await _solicitudService.getSolicitudById(widget.solicitudId);

      if (!mounted) return;

      setState(() {
        _solicitud = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Color _getEstadoColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return Colors.orange;
      case 'en_revision':
        return Colors.amber;
      case 'aceptada':
        return Colors.blue;
      case 'en_proceso':
        return Colors.indigo;
      case 'atendido':
        return Colors.green;
      case 'rechazada':
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _textoOrDefault(String? value, {String fallback = 'No especificado'}) {
    if (value == null || value.trim().isEmpty) return fallback;
    return value.trim();
  }

  String _formatFecha(DateTime fecha) {
    final d = fecha.day.toString().padLeft(2, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final y = fecha.year.toString();
    final h = fecha.hour.toString().padLeft(2, '0');
    final min = fecha.minute.toString().padLeft(2, '0');
    return '$d/$m/$y $h:$min';
  }

  List<EvidenciaSolicitudModel> _evidenciasPorTipo(String tipo) {
    return (_solicitud?.evidencias ?? [])
        .where((e) => e.tipo.toLowerCase() == tipo.toLowerCase())
        .toList()
      ..sort((a, b) => a.orden.compareTo(b.orden));
  }

  @override
  Widget build(BuildContext context) {
    final estadoColor = _getEstadoColor(_solicitud?.estado ?? '');

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 760),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(28),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Scaffold(
            backgroundColor: const Color(0xFFF8F9FA),
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              foregroundColor: Colors.black,
              title: const Text('Detalle de solicitud'),
              centerTitle: true,
              actions: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            body: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  )
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 52,
                                color: Colors.redAccent,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'No se pudo cargar el detalle',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _error ?? '',
                                style: const TextStyle(
                                  color: Colors.black54,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 18),
                              ElevatedButton(
                                onPressed: _loadDetalle,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Reintentar'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _solicitud == null
                        ? const Center(
                            child: Text('No hay información disponible'),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(color: Colors.black12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              _textoOrDefault(
                                                _solicitud!.titulo,
                                                fallback:
                                                    'Solicitud #${_solicitud!.id}',
                                              ),
                                              style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 7,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  estadoColor.withOpacity(0.12),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              _solicitud!.estado.toUpperCase(),
                                              style: TextStyle(
                                                color: estadoColor,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        _textoOrDefault(_solicitud!.descripcion),
                                        style: const TextStyle(
                                          color: Colors.black87,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          _InfoChip(
                                            icon: Icons.confirmation_number_outlined,
                                            label: 'ID ${_solicitud!.id}',
                                          ),
                                          _InfoChip(
                                            icon: Icons.directions_car_outlined,
                                            label:
                                                'Vehículo ${_solicitud!.vehiculoId}',
                                          ),
                                          if ((_solicitud!.tipoProblemaReportado ?? '')
                                              .isNotEmpty)
                                            _InfoChip(
                                              icon: Icons.build_circle_outlined,
                                              label: _solicitud!
                                                  .tipoProblemaReportado!,
                                            ),
                                          if ((_solicitud!.nivelUrgenciaReportado ?? '')
                                              .isNotEmpty)
                                            _InfoChip(
                                              icon: Icons.warning_amber_rounded,
                                              label: _solicitud!
                                                  .nivelUrgenciaReportado!,
                                            ),
                                          if ((_solicitud!.prioridad ?? '')
                                              .isNotEmpty)
                                            _InfoChip(
                                              icon: Icons.priority_high,
                                              label:
                                                  'Prioridad: ${_solicitud!.prioridad}',
                                            ),
                                          if ((_solicitud!.clasificacionIa ?? '')
                                              .isNotEmpty)
                                            _InfoChip(
                                              icon: Icons.smart_toy_outlined,
                                              label:
                                                  'IA: ${_solicitud!.clasificacionIa}',
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),

                                _SectionCard(
                                  title: 'Ubicación',
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _DetailRow(
                                        label: 'Latitud',
                                        value: _solicitud!.latitud.toString(),
                                      ),
                                      _DetailRow(
                                        label: 'Longitud',
                                        value: _solicitud!.longitud.toString(),
                                      ),
                                      _DetailRow(
                                        label: 'Dirección',
                                        value: _textoOrDefault(
                                          _solicitud!.direccionReferencia,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),

                                _SectionCard(
                                  title: 'Atención',
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _DetailRow(
                                        label: 'Tiempo estimado',
                                        value: _solicitud!.tiempoEstimadoMin !=
                                                null
                                            ? '${_solicitud!.tiempoEstimadoMin} min'
                                            : 'No asignado',
                                      ),
                                      _DetailRow(
                                        label: 'Observaciones del taller',
                                        value: _textoOrDefault(
                                          _solicitud!.observacionesTaller,
                                        ),
                                      ),
                                      _DetailRow(
                                        label: 'Resumen IA',
                                        value: _textoOrDefault(
                                          _solicitud!.resumenIa,
                                        ),
                                      ),
                                      _DetailRow(
                                        label: 'Fecha reporte',
                                        value:
                                            _formatFecha(_solicitud!.fechaReporte),
                                      ),
                                      _DetailRow(
                                        label: 'Última actualización',
                                        value: _formatFecha(
                                          _solicitud!.fechaActualizacion,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),

                                _SectionCard(
                                  title:
                                      'Evidencias (${_solicitud!.evidencias.length})',
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _EvidenciasTextoSection(
                                        evidencias:
                                            _evidenciasPorTipo('texto'),
                                      ),
                                      const SizedBox(height: 12),
                                      _EvidenciasImagenSection(
                                        evidencias:
                                            _evidenciasPorTipo('imagen'),
                                      ),
                                      const SizedBox(height: 12),
                                      _EvidenciasAudioSection(
                                        evidencias:
                                            _evidenciasPorTipo('audio'),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),

                                _SectionCard(
                                  title:
                                      'Historial (${_solicitud!.historial.length})',
                                  child: (_solicitud!.historial.isEmpty)
                                      ? const Text(
                                          'No hay historial disponible.',
                                          style: TextStyle(
                                            color: Colors.black54,
                                          ),
                                        )
                                      : Column(
                                          children: _solicitud!.historial
                                              .map(
                                                (h) => _HistorialTile(
                                                  historial: h,
                                                  formatFecha: _formatFecha,
                                                ),
                                              )
                                              .toList(),
                                        ),
                                ),
                              ],
                            ),
                          ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.black87, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 14, color: Colors.black87),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _EvidenciasTextoSection extends StatelessWidget {
  final List<EvidenciaSolicitudModel> evidencias;

  const _EvidenciasTextoSection({
    required this.evidencias,
  });

  @override
  Widget build(BuildContext context) {
    if (evidencias.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Texto adicional',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 10),
        ...evidencias.map(
          (e) => Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.black12),
            ),
            child: Text(
              e.contenidoTexto ?? 'Sin contenido',
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EvidenciasImagenSection extends StatelessWidget {
  final List<EvidenciaSolicitudModel> evidencias;

  const _EvidenciasImagenSection({
    required this.evidencias,
  });

  @override
  Widget build(BuildContext context) {
    if (evidencias.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Imágenes',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: evidencias.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final e = evidencias[index];

              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 110,
                  color: const Color(0xFFE9ECEF),
                  child: (e.urlArchivo != null && e.urlArchivo!.isNotEmpty)
                      ? Image.network(
                          e.urlArchivo!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: Colors.black54,
                            ),
                          ),
                        )
                      : const Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color: Colors.black54,
                          ),
                        ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
class _EvidenciasAudioSection extends StatelessWidget {
  final List<EvidenciaSolicitudModel> evidencias;

  const _EvidenciasAudioSection({
    required this.evidencias,
  });

  @override
  Widget build(BuildContext context) {
    if (evidencias.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Audios',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 10),
        ...evidencias.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: (e.urlArchivo != null && e.urlArchivo!.trim().isNotEmpty)
                ? AudioMessagePlayerWidget(
                    audioUrl: e.urlArchivo!,
                    title: e.nombreArchivo ?? 'Audio adjunto',
                  )
                : Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.mic_off_outlined, color: Colors.black54),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Este audio no tiene URL disponible',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _HistorialTile extends StatelessWidget {
  final HistorialSolicitudModel historial;
  final String Function(DateTime fecha) formatFecha;

  const _HistorialTile({
    required this.historial,
    required this.formatFecha,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            historial.estadoNuevo,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Fecha: ${formatFecha(historial.fecha)}',
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
          if ((historial.accion ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Acción: ${historial.accion}',
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13,
              ),
            ),
          ],
          if ((historial.observacion ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Obs: ${historial.observacion}',
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}