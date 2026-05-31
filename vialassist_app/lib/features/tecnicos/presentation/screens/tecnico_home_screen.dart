import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vialassist_app/features/solicitudes/data/models/solicitud_model.dart';
import 'package:vialassist_app/features/tecnicos/data/services/tecnico_asignaciones_service.dart';
import 'package:vialassist_app/features/tecnicos/presentation/widgets/tecnico_actualizar_estado_modal.dart';
import 'package:vialassist_app/features/tecnicos/presentation/widgets/tecnico_asignacion_activa_panel.dart';
import 'package:vialassist_app/features/tecnicos/presentation/widgets/tecnico_home_map_placeholder.dart';
import 'package:vialassist_app/features/tecnicos/presentation/widgets/tecnico_solicitud_detalle_modal.dart';

class TecnicoHomeScreen extends StatefulWidget {
  const TecnicoHomeScreen({super.key});

  @override
  State<TecnicoHomeScreen> createState() => _TecnicoHomeScreenState();
}

class _TecnicoHomeScreenState extends State<TecnicoHomeScreen> {
  final TecnicoAsignacionesService _service = TecnicoAsignacionesService();

  static const List<String> _estadosActivos = [
    'asignado',
    'en_camino',
    'llego_al_cliente',
    'en_diagnostico',
    'en_reparacion',
  ];

  bool _isLoading = true;
  bool _panelVisible = true;
  bool _modalEstadoAbierto = false;
  String? _error;

  Timer? _pollingTimer;

  SolicitudModel? _asignacionActiva;

  @override
  void initState() {
    super.initState();
    _cargarInicial();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _cargarInicial() async {
    await _loadAsignacionActiva();
    if (mounted) {
      _iniciarPolling();
    }
  }

  void _iniciarPolling() {
    _pollingTimer?.cancel();

    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) async {
      if (!mounted || _modalEstadoAbierto) return;
      await _loadAsignacionActiva(mostrarCarga: false);
    });
  }

  Future<void> _loadAsignacionActiva({bool mostrarCarga = true}) async {
    if (mostrarCarga) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final data = await _service.getMisAsignaciones();

      SolicitudModel? activa;
      for (final item in data) {
        final estado = (item.asignacionTecnico?.estado ?? '').toLowerCase();
        if (_estadosActivos.contains(estado)) {
          activa = item;
          break;
        }
      }

      if (!mounted) return;

      setState(() {
        _asignacionActiva = activa;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Error al cargar asignación activa: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _abrirDetalleSolicitud(SolicitudModel solicitud) async {
    try {
      final solicitudCompleta =
          await _service.getAsignacionBySolicitudId(solicitud.id);

      if (!mounted) return;

      await showTecnicoSolicitudDetalleModal(
        context: context,
        solicitud: solicitudCompleta,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cargar el detalle: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    await _loadAsignacionActiva(mostrarCarga: false);
  }

  Future<void> _mostrarModalActualizarEstado(SolicitudModel solicitud) async {
    _modalEstadoAbierto = true;

    final actualizado = await showTecnicoActualizarEstadoModal(
      context: context,
      solicitud: solicitud,
    );

    _modalEstadoAbierto = false;

    if (actualizado == true) {
      await _loadAsignacionActiva(mostrarCarga: false);
    }
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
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
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 56,
                color: Colors.red.shade600,
              ),
              const SizedBox(height: 14),
              const Text(
                'No se pudo cargar la vista',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error ?? 'Ocurrió un error inesperado',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _loadAsignacionActiva,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(22),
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
      child: const Column(
        children: [
          Icon(
            Icons.engineering_outlined,
            size: 56,
            color: Colors.black,
          ),
          SizedBox(height: 14),
          Text(
            'Aún no tienes asignaciones activas',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Cuando se te asigne una solicitud activa, aparecerá aquí con su seguimiento y acciones rápidas.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapOverlay() {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.96),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.map_outlined,
                    size: 42,
                    color: Colors.black,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Aquí se mostrará el mapa',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Cuando tengas una asignación activa, aquí verás tu ubicación, la del cliente y la ruta de seguimiento.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Colors.black54,
                      height: 1.5,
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

  Widget _buildMapSection(SolicitudModel? activa) {
    final mapHeight = MediaQuery.of(context).size.height * 0.50;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: mapHeight,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                ignoring: activa == null,
                child: Opacity(
                  opacity: activa == null ? 0.55 : 1,
                  child: TecnicoHomeMapPlaceholder(
                    solicitud: activa,
                  ),
                ),
              ),
            ),
            if (activa == null) _buildMapOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    final activa = _asignacionActiva;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const SizedBox(height: 10),
          _buildMapSection(activa),
          const SizedBox(height: 16),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _loadAsignacionActiva(mostrarCarga: false),
              color: Colors.black,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  if (activa != null)
                    TecnicoAsignacionActivaPanel(
                      solicitud: activa,
                      visible: _panelVisible,
                      onToggleVisible: () {
                        setState(() {
                          _panelVisible = !_panelVisible;
                        });
                      },
                      onVerDetalle: () => _abrirDetalleSolicitud(activa),
                      onActualizarEstado: () =>
                          _mostrarModalActualizarEstado(activa),
                    )
                  else
                    _buildEmptyCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      body: _isLoading
          ? const SafeArea(
              child: Center(
                child: CircularProgressIndicator(color: Colors.black),
              ),
            )
          : _error != null
              ? _buildErrorState()
              : _buildBody(),
    );
  }
}