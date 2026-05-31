import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:vialassist_app/features/solicitudes/data/models/solicitud_model.dart';
import 'package:vialassist_app/features/tecnicos/data/models/google_route_result.dart';
import 'package:vialassist_app/features/tecnicos/data/models/tecnico_model.dart';
import 'package:vialassist_app/features/tecnicos/data/models/tecnico_requests.dart';
import 'package:vialassist_app/features/tecnicos/data/services/google_routes_service.dart';
import 'package:vialassist_app/features/tecnicos/data/services/tecnico_service.dart';

enum SimulacionTecnicoEstado {
  inactivo,
  enRuta,
  pausado,
  finalizado,
}

class TecnicoHomeMapPlaceholder extends StatefulWidget {
  final SolicitudModel? solicitud;

  const TecnicoHomeMapPlaceholder({
    super.key,
    required this.solicitud,
  });

  @override
  State<TecnicoHomeMapPlaceholder> createState() =>
      _TecnicoHomeMapPlaceholderState();
}

class _TecnicoHomeMapPlaceholderState extends State<TecnicoHomeMapPlaceholder> {
  final TecnicoService _tecnicoService = TecnicoService();
  final GoogleRoutesService _routesService = GoogleRoutesService();

  GoogleMapController? _mapController;

  TecnicoModel? _miPerfil;
  GoogleRouteResult? _infoRuta;
  List<LatLng> _rutaPuntos = [];

  bool _cargandoMapa = true;
  String? _errorMapa;

  Timer? _simulacionTimer;
  LatLng? _posicionActualSimulada;
  LatLng? _posicionInicialGuardada;

  bool _simulando = false;
  bool _enviandoUbicacion = false;
  bool _ocultarRuta = false;

  int _indiceRuta = 0;
  int _contadorPasosDesdeSync = 0;

  SimulacionTecnicoEstado _estadoSimulacion =
      SimulacionTecnicoEstado.inactivo;

  static const Duration _intervaloSimulacion = Duration(seconds: 1);
  static const int _syncCadaNPuntos = 4;

  LatLng? get _posTecnicoInicial {
    final lat = _miPerfil?.latitudActual;
    final lng = _miPerfil?.longitudActual;
    if (lat == null || lng == null) return null;
    return LatLng(lat, lng);
  }

  LatLng? get _posTecnicoVisual =>
      _posicionActualSimulada ?? _posicionInicialGuardada ?? _posTecnicoInicial;

  LatLng? get _posSolicitud {
    final solicitud = widget.solicitud;
    if (solicitud == null) return null;

    final lat = solicitud.latitud;
    final lng = solicitud.longitud;
    if (lat == null || lng == null) return null;

    return LatLng(lat, lng);
  }

  bool get _tieneAlgo => _posTecnicoVisual != null || _posSolicitud != null;

  bool get _puedeSimular =>
      !_cargandoMapa &&
      _rutaPuntos.isNotEmpty &&
      _posSolicitud != null &&
      _estadoSimulacion != SimulacionTecnicoEstado.finalizado;

  CameraPosition get _initialCameraPosition {
    if (_posTecnicoVisual != null) {
      return CameraPosition(target: _posTecnicoVisual!, zoom: 14.5);
    }

    if (_posSolicitud != null) {
      return CameraPosition(target: _posSolicitud!, zoom: 14.5);
    }

    return const CameraPosition(
      target: LatLng(-17.7833, -63.1821),
      zoom: 12,
    );
  }

  @override
  void initState() {
    super.initState();
    _cargarMapaCompleto();
  }

  @override
  void didUpdateWidget(covariant TecnicoHomeMapPlaceholder oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.solicitud?.id != widget.solicitud?.id) {
      _detenerSimulacion();
      _cargarMapaCompleto();
    }
  }

  @override
  void dispose() {
    _simulacionTimer?.cancel();
    super.dispose();
  }

  Future<void> _cargarMapaCompleto() async {
    if (!mounted) return;

    setState(() {
      _cargandoMapa = true;
      _errorMapa = null;
      _miPerfil = null;
      _infoRuta = null;
      _rutaPuntos = [];
      _posicionActualSimulada = null;
      _posicionInicialGuardada = null;
      _indiceRuta = 0;
      _contadorPasosDesdeSync = 0;
      _estadoSimulacion = SimulacionTecnicoEstado.inactivo;
      _simulando = false;
      _ocultarRuta = false;
    });

    _simulacionTimer?.cancel();

    try {
      final perfil = await _tecnicoService.obtenerMiPerfilTecnico();
      if (!mounted) return;

      _miPerfil = perfil;
      _posicionInicialGuardada = _posTecnicoInicial;

      if (_posicionInicialGuardada != null && _posSolicitud != null) {
        final ruta = await _routesService.obtenerRuta(
          originLat: _posicionInicialGuardada!.latitude,
          originLng: _posicionInicialGuardada!.longitude,
          destLat: _posSolicitud!.latitude,
          destLng: _posSolicitud!.longitude,
        );

        _infoRuta = ruta;
        _rutaPuntos = _decodePolyline(ruta.encodedPolyline);

        if (_rutaPuntos.isNotEmpty) {
          _posicionActualSimulada = _rutaPuntos.first;
        } else {
          _posicionActualSimulada = _posicionInicialGuardada;
        }
      } else {
        _posicionActualSimulada = _posicionInicialGuardada;
      }

      if (!mounted) return;

      setState(() {
        _cargandoMapa = false;
      });

      await Future.delayed(const Duration(milliseconds: 300));
      await _fitBounds();
    } catch (e, stack) {
  debugPrint('ERROR CARGANDO MAPA: $e');
  debugPrint('STACK: $stack');

  if (!mounted) return;

  setState(() {
    _errorMapa = 'No se pudo cargar el mapa: $e';
    _cargandoMapa = false;
  });
}
  }

  List<LatLng> _decodePolyline(String encoded) {
    final polylinePoints = PolylinePoints();
    final decoded = polylinePoints.decodePolyline(encoded);

    return decoded
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList();
  }

  void _toggleSimulacion() {
    if (_simulando) {
      _pausarSimulacion();
    } else {
      _iniciarSimulacion();
    }
  }

  void _iniciarSimulacion() {
    if (_rutaPuntos.isEmpty) return;

    // ✅ Si ya finalizó, no vuelve a reconstruir ni reiniciar solo.
    if (_estadoSimulacion == SimulacionTecnicoEstado.finalizado) {
      return;
    }

    if (_estadoSimulacion == SimulacionTecnicoEstado.inactivo) {
      _indiceRuta = 0;
      _contadorPasosDesdeSync = 0;
      _ocultarRuta = false;
      _posicionActualSimulada = _rutaPuntos.first;
    }

    _simulacionTimer?.cancel();

    setState(() {
      _simulando = true;
      _estadoSimulacion = SimulacionTecnicoEstado.enRuta;
    });

    _simulacionTimer = Timer.periodic(_intervaloSimulacion, (_) {
      _avanzarSimulacion();
    });
  }

  void _pausarSimulacion() {
    _simulacionTimer?.cancel();
    _simulacionTimer = null;

    if (!mounted) return;

    setState(() {
      _simulando = false;
      _estadoSimulacion = SimulacionTecnicoEstado.pausado;
    });
  }

  void _detenerSimulacion() {
    _simulacionTimer?.cancel();
    _simulacionTimer = null;
    _simulando = false;
  }

  void _reiniciarSimulacion() {
    _detenerSimulacion();

    setState(() {
      _indiceRuta = 0;
      _contadorPasosDesdeSync = 0;
      _estadoSimulacion = SimulacionTecnicoEstado.inactivo;
      _ocultarRuta = false;
      _posicionActualSimulada =
          _rutaPuntos.isNotEmpty ? _rutaPuntos.first : _posicionInicialGuardada;
    });

    _fitBounds();
  }

  Future<void> _avanzarSimulacion() async {
    if (!mounted) return;
    if (_rutaPuntos.isEmpty) return;

    if (_indiceRuta < _rutaPuntos.length - 1) {
      _indiceRuta++;
      _posicionActualSimulada = _rutaPuntos[_indiceRuta];

      if (mounted) {
        setState(() {});
      }

      await _seguirTecnicoConCamara();
      await _sincronizarUbicacionSiCorresponde();
      return;
    }

    await _finalizarSimulacion();
  }

  Future<void> _finalizarSimulacion() async {
    _simulacionTimer?.cancel();
    _simulacionTimer = null;

    if (_rutaPuntos.isNotEmpty) {
      _posicionActualSimulada = _rutaPuntos.last;
    }

    _simulando = false;
    _estadoSimulacion = SimulacionTecnicoEstado.finalizado;
    _contadorPasosDesdeSync = 0;
    _ocultarRuta = true;

    if (mounted) {
      setState(() {});
    }

    await _seguirTecnicoConCamara();
    await _forzarSyncUbicacion();
  }

  Future<void> _seguirTecnicoConCamara() async {
    if (_mapController == null || _posicionActualSimulada == null) return;

    await _mapController!.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: _posicionActualSimulada!,
          zoom: 16,
        ),
      ),
    );
  }

  Future<void> _sincronizarUbicacionSiCorresponde() async {
    _contadorPasosDesdeSync++;

    if (_contadorPasosDesdeSync >= _syncCadaNPuntos) {
      _contadorPasosDesdeSync = 0;
      await _actualizarUbicacionBackend();
    }
  }

  Future<void> _forzarSyncUbicacion() async {
    _contadorPasosDesdeSync = 0;
    await _actualizarUbicacionBackend();
  }

  Future<void> _actualizarUbicacionBackend() async {
    if (_enviandoUbicacion) return;
    if (_posicionActualSimulada == null) return;

    _enviandoUbicacion = true;

    try {
      await _tecnicoService.actualizarMiUbicacion(
        TecnicoUbicacionUpdateRequestModel(
          latitudActual: _posicionActualSimulada!.latitude,
          longitudActual: _posicionActualSimulada!.longitude,
        ),
      );
    } catch (e) {
      debugPrint('Error actualizando ubicación del técnico: $e');
    } finally {
      _enviandoUbicacion = false;
    }
  }
    Set<Marker> _buildMarkers() {
    final markers = <Marker>{};

    if (_posTecnicoVisual != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('tecnico'),
          position: _posTecnicoVisual!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
          infoWindow: InfoWindow(
            title: 'Tu ubicación',
            snippet: _miPerfil?.codigoTecnico ?? 'Técnico',
          ),
          zIndex: 2,
        ),
      );
    }

    if (_posSolicitud != null && widget.solicitud != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('solicitud'),
          position: _posSolicitud!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed,
          ),
          infoWindow: InfoWindow(
            title: 'Solicitud #${widget.solicitud!.id}',
            snippet: widget.solicitud!.direccionReferencia ??
                widget.solicitud!.tipoProblemaReportado ??
                'Ubicación del cliente',
          ),
          zIndex: 1,
        ),
      );
    }

    return markers;
  }

  Set<Polyline> _buildPolylines() {
    if (_ocultarRuta) return {};
    if (_rutaPuntos.length < 2) return {};

    final rutaPendiente = _rutaPuntos.sublist(
      min(_indiceRuta, _rutaPuntos.length - 1),
    );

    return {
      Polyline(
        polylineId: const PolylineId('ruta_tecnico_cliente_base'),
        points: _rutaPuntos,
        width: 5,
        color: Colors.black26,
        geodesic: true,
      ),
      if (rutaPendiente.length >= 2)
        Polyline(
          polylineId: const PolylineId('ruta_tecnico_cliente_activa'),
          points: rutaPendiente,
          width: _simulando ? 7 : 6,
          color: _simulando
              ? Colors.black
              : Colors.black.withOpacity(0.75),
          geodesic: true,
          startCap: Cap.roundCap,
          endCap: Cap.roundCap,
          jointType: JointType.round,
        )
      else
        Polyline(
          polylineId: const PolylineId('ruta_tecnico_cliente_visible'),
          points: _rutaPuntos,
          width: 6,
          color: Colors.black.withOpacity(0.65),
          geodesic: true,
          startCap: Cap.roundCap,
          endCap: Cap.roundCap,
          jointType: JointType.round,
        ),
    };
  }

  Future<void> _fitBounds() async {
    if (_mapController == null) return;

    final puntos = <LatLng>[
      if (_posTecnicoVisual != null) _posTecnicoVisual!,
      if (_posSolicitud != null) _posSolicitud!,
      if (!_ocultarRuta) ..._rutaPuntos,
    ];

    if (puntos.isEmpty) return;

    if (puntos.length == 1) {
      await _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: puntos.first, zoom: 15),
        ),
      );
      return;
    }

    double minLat = puntos.first.latitude;
    double maxLat = puntos.first.latitude;
    double minLng = puntos.first.longitude;
    double maxLng = puntos.first.longitude;

    for (final p in puntos) {
      minLat = min(minLat, p.latitude);
      maxLat = max(maxLat, p.latitude);
      minLng = min(minLng, p.longitude);
      maxLng = max(maxLng, p.longitude);
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    try {
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 80),
      );
    } catch (_) {
      await Future.delayed(const Duration(milliseconds: 300));
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 80),
      );
    }
  }

  String _textoEstadoSimulacion() {
    switch (_estadoSimulacion) {
      case SimulacionTecnicoEstado.inactivo:
        return 'Lista para simular';
      case SimulacionTecnicoEstado.enRuta:
        return 'Técnico en camino al cliente';
      case SimulacionTecnicoEstado.pausado:
        return 'Simulación pausada';
      case SimulacionTecnicoEstado.finalizado:
        return 'Simulación finalizada';
    }
  }

  double _progresoActual() {
    if (_rutaPuntos.isEmpty) return 0;
    if (_estadoSimulacion == SimulacionTecnicoEstado.finalizado) return 1;
    return (_indiceRuta + 1) / _rutaPuntos.length;
  }

  String _formatearKm(int metros) {
    final km = metros / 1000;
    if (km >= 10) return '${km.toStringAsFixed(1)} km';
    return '${km.toStringAsFixed(2)} km';
  }

  String _formatearDuracion(int segundos) {
    if (segundos <= 0) return '--';

    final minutos = (segundos / 60).ceil();
    final horas = minutos ~/ 60;
    final restoMin = minutos % 60;

    if (horas > 0) {
      if (restoMin == 0) return '${horas}h';
      return '${horas}h ${restoMin}min';
    }

    return '$minutos min';
  }

  Widget _buildEmptyState() {
    final tieneSolicitud = widget.solicitud != null;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF111827),
            Color(0xFF1F2937),
            Color(0xFF0F172A),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.08,
              child: Icon(
                Icons.map_rounded,
                size: 220,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.location_on_outlined, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Mapa técnico',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  tieneSolicitud
                      ? 'No hay coordenadas suficientes'
                      : 'Sin asignación activa',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tieneSolicitud
                      ? 'No se pudo obtener tu ubicación actual o la de la solicitud.'
                      : 'Cuando tengas una asignación activa, aquí mostraremos tu ubicación, la del cliente y la ruta.',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
    @override
  Widget build(BuildContext context) {
    if (_cargandoMapa) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: const Color(0xFF111827),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (_errorMapa != null) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: const Color(0xFF111827),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Text(
              _errorMapa!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ),
      );
    }

    if (!_tieneAlgo) {
      return _buildEmptyState();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialCameraPosition,
            markers: _buildMarkers(),
            polylines: _buildPolylines(),
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: true,
            onMapCreated: (controller) async {
              _mapController = controller;
              await _fitBounds();
            },
          ),

          Positioned(
            top: 14,
            left: 14,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.52),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Resumen de ruta',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _RouteMetricRow(
                    dotColor: Colors.black,
                    title: 'Técnico → cliente',
                    kmText: _formatearKm(_infoRuta?.distanceMeters ?? 0),
                    timeText: _formatearDuracion(
                      _infoRuta?.durationSeconds ?? 0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.assignment_outlined,
                          color: Color(0xFFFACC15),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Solicitud',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          widget.solicitud != null
                              ? '#${widget.solicitud!.id}'
                              : '--',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_infoRuta == null &&
              _posTecnicoVisual != null &&
              _posSolicitud != null)
            Positioned(
              top: 150,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Calculando ruta...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          Positioned(
            bottom: 14,
            left: 14,
            right: 14,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.50),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _textoEstadoSimulacion(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // ▶️ PLAY / PAUSE
                      InkWell(
                        onTap: (_cargandoMapa ||
                                !_rutaPuntos.isNotEmpty ||
                                _estadoSimulacion ==
                                    SimulacionTecnicoEstado.finalizado)
                            ? null
                            : _toggleSimulacion,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: _estadoSimulacion ==
                                    SimulacionTecnicoEstado.finalizado
                                ? Colors.white24
                                : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _simulando
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.black,
                            size: 18,
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      // 🔁 REINICIAR
                      InkWell(
                        onTap: _rutaPuntos.isEmpty ? null : _reiniciarSimulacion,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.restart_alt_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      minHeight: 8,
                      value: _progresoActual(),
                      backgroundColor: Colors.white12,
                      valueColor: const AlwaysStoppedAnimation(Colors.black),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _LegendRow(
                    color: const Color(0xFF38BDF8),
                    text: _posTecnicoVisual != null
                        ? 'Tu ubicación actual'
                        : 'Ubicación de técnico no disponible',
                  ),
                  const SizedBox(height: 8),
                  _LegendRow(
                    color: const Color(0xFFEF4444),
                    text: _posSolicitud != null
                        ? 'Ubicación de la solicitud'
                        : 'Ubicación de solicitud no disponible',
                  ),
                  if (_rutaPuntos.isNotEmpty && !_ocultarRuta) ...[
                    const SizedBox(height: 10),
                    const _LegendLineRow(
                      color: Colors.black,
                      text: 'Ruta técnico → cliente',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendRow({
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendLineRow extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendLineRow({
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 4,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _RouteMetricRow extends StatelessWidget {
  final Color dotColor;
  final String title;
  final String kmText;
  final String timeText;

  const _RouteMetricRow({
    required this.dotColor,
    required this.title,
    required this.kmText,
    required this.timeText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            kmText,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            timeText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}