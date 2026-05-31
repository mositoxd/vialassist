import 'package:flutter/material.dart';
import 'package:vialassist_app/features/notifications/data/models/notificacion_model.dart';
import 'package:vialassist_app/features/notifications/data/models/notificaciones_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificacionesService _service = NotificacionesService();

  bool _loading = true;
  List<NotificacionModel> _notificaciones = [];
  int _noLeidas = 0;

  @override
  void initState() {
    super.initState();
    _cargarNotificaciones();
  }

  Future<void> _cargarNotificaciones() async {
    setState(() => _loading = true);

    try {
      final response = await _service.obtenerMisNotificaciones();

      if (!mounted) return;

      setState(() {
        _notificaciones = response.items;
        _noLeidas = response.noLeidas;
      });
    } catch (_) {
      _showError('Error cargando notificaciones');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _marcarComoLeida(NotificacionModel n) async {
    if (n.leida) return;

    try {
      await _service.marcarComoLeida(n.id);

      if (!mounted) return;

      setState(() {
        final index = _notificaciones.indexWhere((e) => e.id == n.id);

        if (index != -1) {
          _notificaciones[index] = NotificacionModel(
            id: n.id,
            usuarioId: n.usuarioId,
            solicitudId: n.solicitudId,
            titulo: n.titulo,
            mensaje: n.mensaje,
            tipo: n.tipo,
            canal: n.canal,
            dataJson: n.dataJson,
            leida: true,
            enviada: n.enviada,
            fechaEnvio: n.fechaEnvio,
            fechaLectura: DateTime.now(),
          );
        }

        _noLeidas = _noLeidas > 0 ? _noLeidas - 1 : 0;
      });
    } catch (_) {
      _showError('No se pudo marcar como leída');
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

  IconData _iconByType(String? tipo) {
    switch (tipo) {
      case 'solicitud':
        return Icons.car_repair_outlined;
      case 'pago':
        return Icons.payments_outlined;
      case 'sistema':
        return Icons.settings_outlined;
      case 'verificacion':
        return Icons.verified_user_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color _colorByType(String? tipo) {
    switch (tipo) {
      case 'solicitud':
        return Colors.orange;
      case 'pago':
        return Colors.green;
      case 'sistema':
        return Colors.blue;
      case 'verificacion':
        return Colors.purple;
      default:
        return Colors.blueGrey;
    }
  }

  String _formatFecha(DateTime? fecha) {
    if (fecha == null) return '';

    final now = DateTime.now();
    final diff = now.difference(fecha.toLocal());

    if (diff.inMinutes < 1) return 'Ahora';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    if (diff.inDays == 1) return 'Ayer';
    if (diff.inDays < 7) return 'Hace ${diff.inDays} días';

    final day = fecha.day.toString().padLeft(2, '0');
    final month = fecha.month.toString().padLeft(2, '0');
    final year = fecha.year.toString();

    return '$day/$month/$year';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              noLeidas: _noLeidas,
              onRefresh: _cargarNotificaciones,
            ),
            Expanded(
              child: _loading
                  ? const _LoadingState()
                  : _notificaciones.isEmpty
                      ? const _EmptyState()
                      : RefreshIndicator(
                          onRefresh: _cargarNotificaciones,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(14, 6, 14, 18),
                            itemCount: _notificaciones.length,
                            itemBuilder: (_, index) {
                              final n = _notificaciones[index];

                              return _NotificacionItem(
                                notificacion: n,
                                icon: _iconByType(n.tipo),
                                color: _colorByType(n.tipo),
                                fechaTexto: _formatFecha(n.fechaEnvio),
                                onTap: () => _marcarComoLeida(n),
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
  final int noLeidas;
  final Future<void> Function() onRefresh;

  const _Header({
    required this.noLeidas,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notificaciones',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  noLeidas > 0
                      ? '$noLeidas sin leer'
                      : 'Alertas y actualizaciones',
                  style: TextStyle(
                    fontSize: 13,
                    color: noLeidas > 0
                        ? Colors.orange.shade800
                        : Colors.grey.shade600,
                    fontWeight:
                        noLeidas > 0 ? FontWeight.w700 : FontWeight.w400,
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
    );
  }
}

class _NotificacionItem extends StatelessWidget {
  final NotificacionModel notificacion;
  final IconData icon;
  final Color color;
  final String fechaTexto;
  final VoidCallback onTap;

  const _NotificacionItem({
    required this.notificacion,
    required this.icon,
    required this.color,
    required this.fechaTexto,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLeida = notificacion.leida;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isLeida ? Colors.white : const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isLeida
                ? const Color(0xFFE5E7EB)
                : Colors.blue.withOpacity(0.35),
          ),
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
            Stack(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                if (!isLeida)
                  Positioned(
                    right: 2,
                    top: 2,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
              ],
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
                          notificacion.titulo,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFF111827),
                            fontSize: 15.5,
                            fontWeight:
                                isLeida ? FontWeight.w600 : FontWeight.w800,
                          ),
                        ),
                      ),
                      if (fechaTexto.isNotEmpty) ...[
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
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    notificacion.mensaje,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
                  if ((notificacion.tipo ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 9),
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
                        notificacion.tipo!.toUpperCase(),
                        style: TextStyle(
                          color: color,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey.shade400,
            ),
          ],
        ),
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
        color: Colors.orange,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {},
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.62,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    color: Colors.grey.shade400,
                    size: 70,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'No tienes notificaciones',
                    style: TextStyle(
                      color: Color(0xFF111827),
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Cuando haya alertas aparecerán aquí.',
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