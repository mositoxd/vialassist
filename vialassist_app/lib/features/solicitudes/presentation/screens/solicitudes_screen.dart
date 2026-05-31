import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vialassist_app/features/solicitudes/presentation/screens/create_solicitud_screen.dart';
import '../widgets/solicitud_servicio_detalle_modal.dart';
import '../../data/models/solicitud_model.dart';
import '../../data/services/solicitud_service.dart';
import '../widgets/solicitud_detalle_modal.dart';

class SolicitudesScreen extends StatefulWidget {
  const SolicitudesScreen({super.key});

  @override
  State<SolicitudesScreen> createState() => _SolicitudesScreenState();
}

class _SolicitudesScreenState extends State<SolicitudesScreen> {
  final SolicitudService _solicitudService = SolicitudService();

  bool _loading = true;
  String? _error;
  List<SolicitudModel> _solicitudes = [];

  SolicitudModel? _trackingSolicitud;
  bool _showTrackingPanel = false;
  bool _trackingLoading = false;

  Timer? _trackingTimer;
  Timer? _autoHideTimer;

  static const Duration _pollingDuration = Duration(seconds: 3);
  static const Duration _autoHideDuration = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    _loadSolicitudes(initialLoad: true);
  }

  @override
  void dispose() {
    _stopTracking();
    super.dispose();
  }
  
  Future<void> _openServicioDetalle(SolicitudModel solicitud) async {
  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) => SolicitudServicioDetalleModal(solicitud: solicitud),
  );

  await _loadSolicitudes();
}

bool _puedeVerServicioDetalle(SolicitudModel s) {
  return s.estado.toLowerCase() == 'finalizado';
}

  Future<void> _loadSolicitudes({bool initialLoad = false}) async {
    if (mounted) {
      setState(() {
        _loading = initialLoad;
        _error = null;
      });
    }

    try {
      final data = await _solicitudService.getMisSolicitudes();

      if (!mounted) return;

      setState(() {
        _solicitudes = data;
        _loading = false;
      });

      _syncTrackingWithSolicitudes();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadSolicitudesSilently() async {
    try {
      final data = await _solicitudService.getMisSolicitudes();

      if (!mounted) return;

      setState(() {
        _solicitudes = data;
      });

      _syncTrackingWithSolicitudes();
    } catch (_) {}
  }

  Future<void> _openDetalle(int solicitudId) async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => SolicitudDetalleModal(solicitudId: solicitudId),
    );

    await _loadSolicitudes();
  }

  Future<void> _goToCrearSolicitud() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CrearSolicitudScreen(),
      ),
    );

    if (!mounted || result == null) return;

    await _loadSolicitudes();

    if (result is SolicitudModel) {
      _startTracking(result);
      return;
    }

    final latestTrackable = _getBestTrackableSolicitud();
    if (latestTrackable != null) {
      _startTracking(latestTrackable);
    }
  }
  Duration _getPollingDuration(SolicitudModel s) {
  final estado = s.estadoAsignacion.toLowerCase();

  if (estado == 'buscando') return Duration(seconds: 10);
  if (estado == 'notificada') return Duration(seconds: 8);
  if (estado == 'asignada') return Duration(seconds: 5);
  if (estado == 'en_proceso') return Duration(seconds: 6);

  return Duration(seconds: 12);
}

  void _startTracking(SolicitudModel solicitud) {
    _trackingTimer?.cancel();
    _autoHideTimer?.cancel();

    setState(() {
      _trackingSolicitud = solicitud;
      _showTrackingPanel = true;
      _trackingLoading = false;
    });

    _pollTrackingNow();

    _trackingTimer = Timer.periodic(
  _getPollingDuration(solicitud),
  (_) => _pollTrackingNow(),
);
  }

  void _stopTracking() {
    _trackingTimer?.cancel();
    _trackingTimer = null;

    _autoHideTimer?.cancel();
    _autoHideTimer = null;
  }

  bool _isTerminal(SolicitudModel s) {
    final estado = s.estado.toLowerCase();
    final estadoAsignacion = s.estadoAsignacion.toLowerCase();
    final estadoTecnico = s.asignacionTecnico?.estado.toLowerCase();

    if (estado == 'atendido') return true;
    if (estado == 'cancelado') return true;
    if (estado == 'rechazada') return true;
    if (estadoAsignacion == 'sin_taller') return true;
    if (estadoTecnico == 'finalizado') return true;
    if (estadoTecnico == 'cancelado') return true;

    return false;
  }

  bool _isTrackable(SolicitudModel s) {
    return !_isTerminal(s);
  }

  SolicitudModel? _getBestTrackableSolicitud() {
    if (_solicitudes.isEmpty) return null;

    final trackables = _solicitudes.where(_isTrackable).toList();
    if (trackables.isEmpty) return null;

    trackables.sort((a, b) => b.fechaReporte.compareTo(a.fechaReporte));
    return trackables.first;
  }

  void _syncTrackingWithSolicitudes() {
    if (_trackingSolicitud != null) {
      final index = _solicitudes.indexWhere((s) => s.id == _trackingSolicitud!.id);

      if (index != -1) {
        final updated = _solicitudes[index];

        setState(() {
          _trackingSolicitud = updated;
        });

        if (_isTerminal(updated)) {
          _trackingTimer?.cancel();
          _scheduleAutoHide();
        } else {
          _ensureTrackingTimer();
        }

        return;
      }
    }

    final best = _getBestTrackableSolicitud();

    if (best != null) {
      if (_trackingSolicitud == null || _trackingSolicitud!.id != best.id || !_showTrackingPanel) {
        _startTracking(best);
      } else {
        _ensureTrackingTimer();
      }
    } else if (_trackingSolicitud != null) {
      _trackingTimer?.cancel();
      _scheduleAutoHide();
    }
  }

  void _ensureTrackingTimer() {
    if (_trackingTimer != null) return;

    _trackingTimer = Timer.periodic(_pollingDuration, (_) {
      _pollTrackingNow();
    });
  }

  Future<void> _pollTrackingNow() async {
    final current = _trackingSolicitud;
    if (current == null) return;
    if (_isTerminal(current)) return;

    try {
      if (mounted) {
        setState(() {
          _trackingLoading = true;
        });
      }

      final updated = await _solicitudService.getSolicitudById(current.id);

      if (!mounted) return;

      setState(() {
        _trackingSolicitud = updated;
        _trackingLoading = false;
      });

      await _loadSolicitudesSilently();

      if (_isTerminal(updated)) {
        _trackingTimer?.cancel();
        _scheduleAutoHide();
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _trackingLoading = false;
      });
    }
  }

  void _scheduleAutoHide() {
    _autoHideTimer?.cancel();
    _autoHideTimer = Timer(_autoHideDuration, () {
      if (!mounted) return;

      setState(() {
        _showTrackingPanel = false;
        _trackingSolicitud = null;
        _trackingLoading = false;
      });
    });
  }

  void _closeTrackingPanel() {
    _stopTracking();

    setState(() {
      _showTrackingPanel = false;
      _trackingSolicitud = null;
      _trackingLoading = false;
    });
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

  Color _getTrackingColor(SolicitudModel s) {
    final estadoTecnico = s.asignacionTecnico?.estado.toLowerCase();

    if (estadoTecnico == 'finalizado') return Colors.green;
    if (estadoTecnico == 'cancelado') return Colors.red;
    if (estadoTecnico == 'en_reparacion') return Colors.indigo;
    if (estadoTecnico == 'en_diagnostico') return Colors.deepPurple;
    if (estadoTecnico == 'llego_al_cliente') return Colors.teal;
    if (estadoTecnico == 'en_camino') return Colors.green;
    if (estadoTecnico == 'asignado') return Colors.blueAccent;

    if (s.estado.toLowerCase() == 'atendido') return Colors.green;
    if (s.estado.toLowerCase() == 'cancelado') return Colors.red;
    if (s.estado.toLowerCase() == 'rechazada') return Colors.red;
    if (s.estadoAsignacion.toLowerCase() == 'sin_taller') return Colors.redAccent;
    if (s.estadoAsignacion.toLowerCase() == 'asignada') return Colors.green;
    if (s.estadoAsignacion.toLowerCase() == 'notificada') return Colors.blue;
    if (s.estadoAsignacion.toLowerCase() == 'buscando') return Colors.orange;

    return _getEstadoColor(s.estado);
  }

  String _buildTitulo(SolicitudModel s) {
    if ((s.titulo ?? '').trim().isNotEmpty) return s.titulo!.trim();
    if ((s.tipoProblemaReportado ?? '').trim().isNotEmpty) {
      return 'Emergencia: ${s.tipoProblemaReportado}';
    }
    return 'Solicitud #${s.id}';
  }

  String _buildSubtitulo(SolicitudModel s) {
    if ((s.descripcion ?? '').trim().isNotEmpty) return s.descripcion!.trim();
    if ((s.direccionReferencia ?? '').trim().isNotEmpty) {
      return s.direccionReferencia!.trim();
    }
    return 'Vehículo ID: ${s.vehiculoId}';
  }

  String _formatFecha(DateTime fecha) {
    final d = fecha.day.toString().padLeft(2, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final y = fecha.year.toString();
    final h = fecha.hour.toString().padLeft(2, '0');
    final min = fecha.minute.toString().padLeft(2, '0');
    return '$d/$m/$y $h:$min';
  }

  String _prettyText(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map((e) => e.isEmpty ? e : '${e[0].toUpperCase()}${e.substring(1)}')
        .join(' ');
  }
_EstadoVisual _getEstadoVisual(SolicitudModel s) {
  final estado = s.estado.toLowerCase();
  final estadoAsignacion = s.estadoAsignacion.toLowerCase();
  final estadoTecnico = s.asignacionTecnico?.estado.toLowerCase();

  // 🔥 SOLO FINALIZADO ES CIERRE REAL
  if (estado == 'finalizado') {
    return const _EstadoVisual(
      titulo: 'Servicio finalizado',
      subtitulo: 'La atención fue completada correctamente.',
      icon: Icons.check_circle,
      progress: 1.0,
    );
  }

  // ❌ CANCELADO
  if (estado == 'cancelado' || estadoTecnico == 'cancelado') {
    return const _EstadoVisual(
      titulo: 'Solicitud cancelada',
      subtitulo: 'La solicitud fue cancelada.',
      icon: Icons.cancel,
      progress: 1.0,
    );
  }

  // ❌ RECHAZADA
  if (estado == 'rechazada') {
    return const _EstadoVisual(
      titulo: 'Solicitud rechazada',
      subtitulo: 'La solicitud fue rechazada durante el flujo de atención.',
      icon: Icons.highlight_off,
      progress: 1.0,
    );
  }

  // 🟡 ATENDIDO (ANTES ERA FINAL → AHORA INTERMEDIO)
  if (estado == 'atendido') {
    return const _EstadoVisual(
      titulo: 'Atención completada',
      subtitulo: 'El técnico finalizó el trabajo. Pendiente de cierre del servicio.',
      icon: Icons.check_circle_outline,
      progress: 0.98,
    );
  }

  // 🟡 ESPERANDO TÉCNICO
  if (estadoAsignacion == 'asignada' &&
      (s.asignacionTecnico == null || !s.asignacionTecnico!.activo)) {
    return _EstadoVisual(
      titulo: 'Esperando asignación de técnico',
      subtitulo: s.tiempoEstimadoMin != null
          ? 'El taller aceptó tu solicitud. ETA: ${s.tiempoEstimadoMin} min. Falta asignar un técnico.'
          : 'El taller aceptó tu solicitud. Falta asignar un técnico.',
      icon: Icons.engineering_outlined,
      progress: 0.72,
    );
  }

  // 🔧 ESTADOS DEL TÉCNICO
  if (s.asignacionTecnico != null && s.asignacionTecnico!.activo) {
    if (estadoTecnico == 'asignado') {
      return const _EstadoVisual(
        titulo: 'Técnico asignado',
        subtitulo: 'Tu solicitud ya tiene un técnico asignado.',
        icon: Icons.engineering,
        progress: 0.78,
      );
    }

    if (estadoTecnico == 'en_camino') {
      return const _EstadoVisual(
        titulo: 'Técnico en camino',
        subtitulo: 'El técnico ya se dirige hacia tu ubicación.',
        icon: Icons.route,
        progress: 0.84,
      );
    }

    if (estadoTecnico == 'llego_al_cliente') {
      return const _EstadoVisual(
        titulo: 'Técnico en el lugar',
        subtitulo: 'El técnico llegó a tu ubicación.',
        icon: Icons.location_on,
        progress: 0.88,
      );
    }

    if (estadoTecnico == 'en_diagnostico') {
      return const _EstadoVisual(
        titulo: 'Diagnóstico en curso',
        subtitulo: 'El técnico está revisando el problema.',
        icon: Icons.manage_search,
        progress: 0.91,
      );
    }

    if (estadoTecnico == 'en_reparacion') {
      return const _EstadoVisual(
        titulo: 'Reparación en curso',
        subtitulo: 'El técnico está trabajando en la solución.',
        icon: Icons.build_circle,
        progress: 0.95,
      );
    }
  }

  // 🔧 EN PROCESO GENERAL
  if (estado == 'en_proceso') {
    return const _EstadoVisual(
      titulo: 'Servicio en proceso',
      subtitulo: 'El taller ya está atendiendo tu emergencia.',
      icon: Icons.build_circle,
      progress: 0.9,
    );
  }

  // ✅ ACEPTADA
  if (estado == 'aceptada') {
    return _EstadoVisual(
      titulo: 'Solicitud aceptada',
      subtitulo: s.tiempoEstimadoMin != null
          ? 'El taller aceptó tu solicitud. ETA: ${s.tiempoEstimadoMin} min.'
          : 'El taller aceptó tu solicitud y va en camino.',
      icon: Icons.check_circle_outline,
      progress: 0.72,
    );
  }

  // 🚚 TALLER ASIGNADO
  if (estadoAsignacion == 'asignada') {
    return _EstadoVisual(
      titulo: 'Taller asignado',
      subtitulo: s.tiempoEstimadoMin != null
          ? 'Un taller aceptó tu solicitud. ETA: ${s.tiempoEstimadoMin} min.'
          : 'Un taller aceptó tu solicitud.',
      icon: Icons.local_shipping,
      progress: 0.65,
    );
  }

  // 🔔 NOTIFICADA
  if (estadoAsignacion == 'notificada') {
    return const _EstadoVisual(
      titulo: 'Esperando respuesta',
      subtitulo: 'Tu solicitud fue enviada a talleres disponibles.',
      icon: Icons.notifications_active,
      progress: 0.5,
    );
  }

  // ❌ SIN TALLER
  if (estadoAsignacion == 'sin_taller') {
    return const _EstadoVisual(
      titulo: 'Sin talleres por ahora',
      subtitulo: 'No encontramos talleres disponibles en este momento.',
      icon: Icons.search_off,
      progress: 1.0,
    );
  }

  // 🔍 BUSCANDO
  if (estadoAsignacion == 'buscando') {
    return const _EstadoVisual(
      titulo: 'Buscando talleres',
      subtitulo: 'Estamos buscando talleres disponibles cerca de ti.',
      icon: Icons.travel_explore,
      progress: 0.3,
    );
  }

  // 🤖 EN REVISIÓN
  if (estado == 'en_revision') {
    return const _EstadoVisual(
      titulo: 'Analizando incidente',
      subtitulo: 'Estamos procesando tu información y evidencias.',
      icon: Icons.smart_toy_outlined,
      progress: 0.2,
    );
  }

  // 📩 DEFAULT
  return const _EstadoVisual(
    titulo: 'Solicitud registrada',
    subtitulo: 'Tu solicitud fue creada correctamente.',
    icon: Icons.mark_email_read,
    progress: 0.12,
  );
}

  Widget _buildEmptyOrError({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? action,
    Color iconColor = Colors.black54,
  }) {
    return ListView(
      children: [
        const SizedBox(height: 120),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Icon(icon, color: iconColor, size: 54),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (action != null) ...[
                  const SizedBox(height: 20),
                  action,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(SolicitudModel s) {
    final estadoVisual = _getEstadoVisual(s);
    final estadoColor = _getTrackingColor(s);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _buildTitulo(s),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: estadoColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  estadoVisual.titulo.toUpperCase(),
                  style: TextStyle(
                    color: estadoColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            estadoVisual.subtitulo,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: estadoVisual.progress,
            minHeight: 8,
            backgroundColor: Colors.black12,
            valueColor: AlwaysStoppedAnimation<Color>(estadoColor),
            borderRadius: BorderRadius.circular(999),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ChipInfo(
                icon: Icons.confirmation_number_outlined,
                label: 'Solicitud ${s.id}',
              ),
              _ChipInfo(
                icon: Icons.directions_car_outlined,
                label: 'Vehículo ${s.vehiculoId}',
              ),
              if ((s.tipoProblemaReportado ?? '').isNotEmpty)
                _ChipInfo(
                  icon: Icons.build_circle_outlined,
                  label: _prettyText(s.tipoProblemaReportado!),
                ),
              if ((s.prioridad ?? '').isNotEmpty)
                _ChipInfo(
                  icon: Icons.priority_high,
                  label: 'Prioridad: ${_prettyText(s.prioridad!)}',
                ),
              if (s.tiempoEstimadoMin != null)
                _ChipInfo(
                  icon: Icons.schedule_outlined,
                  label: '${s.tiempoEstimadoMin} min',
                ),
              if (s.asignacionTecnico == null &&
                  s.estadoAsignacion.toLowerCase() == 'asignada')
                const _ChipInfo(
                  icon: Icons.person_search_outlined,
                  label: 'Esperando técnico',
                ),
              if (s.asignacionTecnico != null && s.asignacionTecnico!.activo)
                _ChipInfo(
                  icon: Icons.engineering,
                  label: _prettyText(s.asignacionTecnico!.estado),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
  children: [
    Expanded(
      child: Text(
        'Reportado: ${_formatFecha(s.fechaReporte)}',
        style: const TextStyle(
          color: Colors.black38,
          fontSize: 12,
        ),
      ),
    ),
    TextButton.icon(
      onPressed: () => _openDetalle(s.id),
      icon: const Icon(
        Icons.remove_red_eye_outlined,
        color: Colors.black,
      ),
      label: const Text(
        'Ver detalle',
        style: TextStyle(color: Colors.black),
      ),
    ),
    if (_puedeVerServicioDetalle(s))
      TextButton.icon(
        onPressed: () => _openServicioDetalle(s),
        icon: const Icon(
          Icons.receipt_long_outlined,
          color: Colors.black,
        ),
        label: const Text(
          'Servicio',
          style: TextStyle(color: Colors.black),
        ),
      ),
  ],
),
        ],
      ),
    );
  }

  Widget _buildTrackingPanel() {
    final solicitud = _trackingSolicitud;
    if (!_showTrackingPanel || solicitud == null) {
      return const SizedBox.shrink();
    }

    final estadoVisual = _getEstadoVisual(solicitud);
    final color = _getTrackingColor(solicitud);

    return Positioned(
      left: 16,
      right: 16,
      bottom: 90,
      child: Material(
        color: Colors.transparent,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: color.withOpacity(0.25)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: color.withOpacity(0.12),
                    child: Icon(
                      estadoVisual.icon,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          estadoVisual.titulo,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          estadoVisual.subtitulo,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _closeTrackingPanel,
                    icon: const Icon(Icons.close, color: Colors.black54),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: estadoVisual.progress,
                minHeight: 10,
                backgroundColor: Colors.black12,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ChipInfo(
                    icon: Icons.confirmation_number_outlined,
                    label: 'Solicitud ${solicitud.id}',
                  ),
                  _ChipInfo(
                    icon: Icons.flag_outlined,
                    label: _prettyText(solicitud.estadoAsignacion),
                  ),
                  if (solicitud.asignacionTecnico == null &&
                      solicitud.estadoAsignacion.toLowerCase() == 'asignada')
                    const _ChipInfo(
                      icon: Icons.person_search_outlined,
                      label: 'Esperando técnico',
                    ),
                  if (solicitud.asignacionTecnico != null &&
                      solicitud.asignacionTecnico!.activo)
                    _ChipInfo(
                      icon: Icons.engineering,
                      label: _prettyText(solicitud.asignacionTecnico!.estado),
                    ),
                  if (solicitud.tiempoEstimadoMin != null)
                    _ChipInfo(
                      icon: Icons.schedule,
                      label: '${solicitud.tiempoEstimadoMin} min',
                    ),
                  if (_trackingLoading)
                    const _ChipInfo(
                      icon: Icons.sync,
                      label: 'Actualizando...',
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _openDetalle(solicitud.id),
                  icon: const Icon(Icons.remove_red_eye_outlined),
                  label: const Text('Ver detalle'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Mis solicitudes'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _loadSolicitudes,
            color: Colors.black,
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  )
                : _error != null
                    ? _buildEmptyOrError(
                        icon: Icons.error_outline,
                        iconColor: Colors.redAccent,
                        title: 'No se pudieron cargar las solicitudes',
                        subtitle: _error ?? '',
                        action: ElevatedButton(
                          onPressed: _loadSolicitudes,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: const Text('Reintentar'),
                        ),
                      )
                    : _solicitudes.isEmpty
                        ? _buildEmptyOrError(
                            icon: Icons.car_crash_outlined,
                            title: 'Aún no tienes solicitudes',
                            subtitle: 'Cuando reportes una emergencia aparecerá aquí.',
                            action: ElevatedButton.icon(
                              onPressed: _goToCrearSolicitud,
                              icon: const Icon(Icons.add),
                              label: const Text('Crear solicitud'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 0,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                            itemCount: _solicitudes.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final s = _solicitudes[index];
                              return _buildCard(s);
                            },
                          ),
          ),
          if (_showTrackingPanel)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: 1,
              child: Container(
                color: Colors.black.withOpacity(0.8),
              ),
            ),
          _buildTrackingPanel(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        onPressed: _goToCrearSolicitud,
        icon: const Icon(Icons.add_alert),
        label: const Text('Nueva solicitud'),
      ),
    );
  }
}

class _EstadoVisual {
  final String titulo;
  final String subtitulo;
  final IconData icon;
  final double progress;

  const _EstadoVisual({
    required this.titulo,
    required this.subtitulo,
    required this.icon,
    required this.progress,
  });
}

class _ChipInfo extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ChipInfo({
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