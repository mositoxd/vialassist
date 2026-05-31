import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:vialassist_app/features/home/presentation/widgets/cliente_home_map_section.dart';
import 'package:vialassist_app/features/home/presentation/widgets/cliente_solicitud_resumen_panel.dart';
import 'package:vialassist_app/features/solicitudes/data/models/solicitud_model.dart';
import 'package:vialassist_app/features/solicitudes/data/services/solicitud_service.dart';
import 'package:vialassist_app/features/solicitudes/presentation/widgets/solicitud_detalle_modal.dart';
import 'package:vialassist_app/features/solicitudes/providers/solicitud_realtime_provider.dart';

class ClienteHomeScreen extends StatefulWidget {
  const ClienteHomeScreen({super.key});

  @override
  State<ClienteHomeScreen> createState() => _ClienteHomeScreenState();
}

class _ClienteHomeScreenState extends State<ClienteHomeScreen>
    with AutomaticKeepAliveClientMixin {
  final SolicitudService _service = SolicitudService();

  static const List<String> _estadosMapaActivo = [
    'aceptada',
    'en_proceso',
  ];

  bool _isLoading = true;
  String? _error;
  bool _cargaInicialRealizada = false;

  SolicitudModel? _solicitudActiva;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_cargaInicialRealizada) {
        _cargaInicialRealizada = true;
        _cargarSolicitudActiva();
      }
    });
  }

  bool _esEstadoMapaActivo(String estado) {
    return _estadosMapaActivo.contains(estado.toLowerCase());
  }

  Future<void> _cargarSolicitudActiva() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _service.getMisSolicitudes();

      final activas = data.where((s) {
        return _esEstadoMapaActivo(s.estado);
      }).toList();

      final solicitudActiva = activas.isNotEmpty ? activas.first : null;

      if (!mounted) return;

      setState(() {
        _solicitudActiva = solicitudActiva;
        _isLoading = false;
        _error = null;
      });

      final realtime = context.read<SolicitudRealtimeProvider>();

      if (solicitudActiva != null) {
        realtime.conectar(solicitudId: solicitudActiva.id);
      } else {
        realtime.desconectar();
        realtime.limpiarDatos();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Error al cargar solicitud activa: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _verDetalle(SolicitudModel solicitud) async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => SolicitudDetalleModal(
        solicitudId: solicitud.id,
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 54,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            const Text(
              'No se pudo cargar el home',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'Error inesperado',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _cargarSolicitudActiva,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Column(
      children: [
        ClienteHomeMapSection(
          key: const ValueKey('home_map_empty'),
          solicitud: null,
          bloqueado: true,
          onSeleccionarSolicitud: null,
        ),
        const SizedBox(height: 16),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.map_outlined,
                size: 50,
                color: Colors.black,
              ),
              SizedBox(height: 12),
              Text(
                'No tienes una solicitud activa',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Cuando una solicitud sea aceptada o esté en proceso, aparecerá aquí automáticamente.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSocketWarning() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.red.withOpacity(0.25),
        ),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.wifi_off_rounded,
            color: Colors.red,
            size: 18,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Seguimiento en tiempo real desconectado',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final realtime = context.watch<SolicitudRealtimeProvider>();

    final solicitud = _solicitudActiva;

    final bool esMismaSolicitud =
        solicitud != null && realtime.solicitudId == solicitud.id;

    final String? estadoActual = esMismaSolicitud
        ? (realtime.estadoSolicitud ?? solicitud.estado)
        : solicitud?.estado;

    final bool mapaBloqueado = solicitud == null ||
        !_esEstadoMapaActivo(
          estadoActual ?? '',
        );

    final bool mostrarWarningSocket = solicitud != null &&
        esMismaSolicitud &&
        !realtime.conectado &&
        !realtime.conectando;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      body: _isLoading
          ? const SafeArea(
              child: Center(
                child: CircularProgressIndicator(
                  color: Colors.black,
                ),
              ),
            )
          : _error != null
              ? _buildError()
              : SafeArea(
                  child: RefreshIndicator(
                    onRefresh: _cargarSolicitudActiva,
                    color: Colors.black,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      children: [
                        const SizedBox(height: 10),

                        if (realtime.conectando)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: LinearProgressIndicator(
                              minHeight: 2,
                              color: Colors.black,
                            ),
                          ),

                        if (mostrarWarningSocket) ...[
                          const SizedBox(height: 10),
                          _buildSocketWarning(),
                        ],

                        const SizedBox(height: 10),

                        if (solicitud == null)
                          _buildEmpty()
                        else ...[
                          ClienteHomeMapSection(
                            key: ValueKey('home_map_${solicitud.id}'),
                            solicitud: solicitud,
                            bloqueado: mapaBloqueado,
                            onSeleccionarSolicitud: null,
                          ),
                          const SizedBox(height: 16),
                          ClienteSolicitudResumenPanel(
                            solicitud: solicitud,
                            totalSolicitudes: 1,
                            onSeleccionarSolicitud: null,
                            onVerDetalle: () => _verDetalle(solicitud),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
    );
  }
}