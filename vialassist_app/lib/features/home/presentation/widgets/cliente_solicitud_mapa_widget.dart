import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import 'package:vialassist_app/features/solicitudes/data/models/solicitud_model.dart';
import 'package:vialassist_app/features/solicitudes/data/models/solicitud_seguimiento_cliente_model.dart';
import 'package:vialassist_app/features/solicitudes/data/services/solicitud_seguimiento_service.dart';
import 'package:vialassist_app/features/solicitudes/providers/solicitud_realtime_provider.dart';
import 'package:vialassist_app/features/tecnicos/data/models/google_route_result.dart';
import 'package:vialassist_app/features/tecnicos/data/services/google_routes_service.dart';

class ClienteSolicitudMapaWidget extends StatefulWidget {
  final SolicitudModel? solicitud;

  const ClienteSolicitudMapaWidget({
    super.key,
    required this.solicitud,
  });

  @override
  State<ClienteSolicitudMapaWidget> createState() =>
      _ClienteSolicitudMapaWidgetState();
}

class _ClienteSolicitudMapaWidgetState
    extends State<ClienteSolicitudMapaWidget> {
  final GoogleRoutesService _routesService = GoogleRoutesService();
  final SolicitudSeguimientoService _seguimientoService =
      SolicitudSeguimientoService();

  GoogleMapController? _mapController;

  SolicitudSeguimientoClienteModel? _seguimiento;
  GoogleRouteResult? _infoRuta;
  List<LatLng> _rutaPuntos = [];

  bool _cargando = true;
  bool _cargandoRuta = false;
  String? _error;

  int? _ultimaSolicitudId;
  String? _ultimaRutaKey;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _inicializarSolicitud();
    });
  }

  @override
  void didUpdateWidget(covariant ClienteSolicitudMapaWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.solicitud?.id != widget.solicitud?.id) {
      _resetState();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _inicializarSolicitud();
      });
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _resetState() {
    _seguimiento = null;
    _infoRuta = null;
    _rutaPuntos = [];
    _error = null;
    _cargando = true;
    _cargandoRuta = false;
    _ultimaSolicitudId = null;
    _ultimaRutaKey = null;
  }

  Future<void> _inicializarSolicitud() async {
    final solicitud = widget.solicitud;

    if (solicitud == null) {
      if (!mounted) return;

      setState(() {
        _cargando = false;
        _error = null;
      });
      return;
    }

    if (_ultimaSolicitudId == solicitud.id && _seguimiento != null) return;

    _ultimaSolicitudId = solicitud.id;

    await _cargarSeguimientoInicial(solicitud.id);
  }

  Future<void> _cargarSeguimientoInicial(int solicitudId) async {
    if (!mounted) return;

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final data = await _seguimientoService.obtenerSeguimientoCliente(
        solicitudId,
      );

      if (!mounted) return;

      setState(() {
        _seguimiento = data;
        _cargando = false;
        _error = null;
      });

      await _actualizarRutaSiHaceFalta();
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _cargando = false;
        _error = 'No se pudo cargar el seguimiento';
      });
    }
  }

  void _aplicarRealtime({
    required SolicitudRealtimeProvider realtime,
  }) {
    if (widget.solicitud == null) return;
    if (realtime.solicitudId != widget.solicitud!.id) return;

    final lat = realtime.tecnicoLatitud;
    final lng = realtime.tecnicoLongitud;

    if (lat == null || lng == null) return;

    final seguimientoActual = _seguimiento;
    if (seguimientoActual == null) return;

    final yaEsMismaUbicacion =
        seguimientoActual.tecnicoLatitud == lat &&
        seguimientoActual.tecnicoLongitud == lng;

    if (yaEsMismaUbicacion) return;

    setState(() {
      _seguimiento = seguimientoActual.copyWith(
        tecnicoLatitud: lat,
        tecnicoLongitud: lng,
        estadoTecnico: realtime.estadoTecnico ?? seguimientoActual.estadoTecnico,
        estadoSolicitud:
            realtime.estadoSolicitud ?? seguimientoActual.estadoSolicitud,
      );
    });

    _actualizarRutaSiHaceFalta();
  }

  LatLng? get _posCliente {
    final seguimiento = _seguimiento;
    if (seguimiento != null) {
      return LatLng(
        seguimiento.clienteLatitud,
        seguimiento.clienteLongitud,
      );
    }

    final s = widget.solicitud;
    if (s == null) return null;

    return LatLng(
      s.latitud,
      s.longitud,
    );
  }

  LatLng? get _posTecnico {
    final seguimiento = _seguimiento;
    if (seguimiento == null) return null;

    final lat = seguimiento.tecnicoLatitud;
    final lng = seguimiento.tecnicoLongitud;

    if (lat == null || lng == null) return null;

    return LatLng(lat, lng);
  }

  bool get _tieneAlgo => _posCliente != null || _posTecnico != null;

  CameraPosition get _initialCameraPosition {
    if (_posTecnico != null) {
      return CameraPosition(
        target: _posTecnico!,
        zoom: 14.5,
      );
    }

    if (_posCliente != null) {
      return CameraPosition(
        target: _posCliente!,
        zoom: 14.5,
      );
    }

    return const CameraPosition(
      target: LatLng(-17.7833, -63.1821),
      zoom: 12,
    );
  }

  Future<void> _actualizarRutaSiHaceFalta() async {
    final tecnico = _posTecnico;
    final cliente = _posCliente;

    if (tecnico == null || cliente == null) {
      await _fitBounds();
      return;
    }

    final rutaKey =
        '${tecnico.latitude.toStringAsFixed(5)},${tecnico.longitude.toStringAsFixed(5)}'
        '->'
        '${cliente.latitude.toStringAsFixed(5)},${cliente.longitude.toStringAsFixed(5)}';

    if (_ultimaRutaKey == rutaKey && _rutaPuntos.isNotEmpty) {
      await _fitBounds();
      return;
    }

    _ultimaRutaKey = rutaKey;

    await _cargarRuta(
      tecnico: tecnico,
      cliente: cliente,
    );
  }

  Future<void> _cargarRuta({
    required LatLng tecnico,
    required LatLng cliente,
  }) async {
    if (!mounted) return;

    setState(() {
      _cargandoRuta = true;
      _infoRuta = null;
      _rutaPuntos = [];
    });

    try {
      final ruta = await _routesService.obtenerRuta(
        originLat: tecnico.latitude,
        originLng: tecnico.longitude,
        destLat: cliente.latitude,
        destLng: cliente.longitude,
      );

      if (!mounted) return;

      setState(() {
        _infoRuta = ruta;
        _rutaPuntos = _decodePolyline(ruta.encodedPolyline);
        _cargandoRuta = false;
      });

      await Future.delayed(const Duration(milliseconds: 250));
      await _fitBounds();
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _cargandoRuta = false;
        _rutaPuntos = [];
      });

      await _fitBounds();
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    final decoded = PolylinePoints().decodePolyline(encoded);

    return decoded
        .map(
          (point) => LatLng(
            point.latitude,
            point.longitude,
          ),
        )
        .toList();
  }

  Set<Marker> _buildMarkers() {
    final markers = <Marker>{};

    if (_posTecnico != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('tecnico_actual'),
          position: _posTecnico!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
          infoWindow: InfoWindow(
            title: _seguimiento?.tecnicoNombre ?? 'Técnico',
            snippet: _prettyText(_seguimiento?.estadoTecnico),
          ),
          zIndex: 2,
        ),
      );
    }

    if (_posCliente != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('cliente_solicitud'),
          position: _posCliente!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed,
          ),
          infoWindow: InfoWindow(
            title: 'Tu ubicación',
            snippet: _seguimiento?.direccionReferencia ??
                widget.solicitud?.direccionReferencia ??
                'Ubicación de la solicitud',
          ),
          zIndex: 1,
        ),
      );
    }

    return markers;
  }

  Set<Polyline> _buildPolylines() {
    if (_rutaPuntos.length < 2) return {};

    return {
      Polyline(
        polylineId: const PolylineId('ruta_base'),
        points: _rutaPuntos,
        width: 5,
        color: Colors.black26,
        geodesic: true,
      ),
      Polyline(
        polylineId: const PolylineId('ruta_tecnico_cliente'),
        points: _rutaPuntos,
        width: 7,
        color: Colors.black,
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
      if (_posTecnico != null) _posTecnico!,
      if (_posCliente != null) _posCliente!,
      ..._rutaPuntos,
    ];

    if (puntos.isEmpty) return;

    if (puntos.length == 1) {
      await _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: puntos.first,
            zoom: 15,
          ),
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
      if (_mapController == null) return;
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 80),
      );
    }
  }

  String _prettyText(String? value) {
    if (value == null || value.trim().isEmpty) return 'Sin estado';

    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (e) => e.isEmpty ? e : '${e[0].toUpperCase()}${e.substring(1)}',
        )
        .join(' ');
  }

  String _formatearKm(int metros) {
    if (metros <= 0) return '--';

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

  Widget _buildLoadingState() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Center(
        child: Padding(
          padding: EdgeInsets.all(22),
          child: Text(
            'No hay coordenadas suficientes para mostrar el mapa.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRouteSummary() {
    final hayTecnico = _posTecnico != null;

    return Positioned(
      top: 14,
      left: 14,
      right: 14,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.52),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white10,
          ),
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
              dotColor: const Color(0xFF38BDF8),
              title: hayTecnico
                  ? 'Técnico → cliente'
                  : 'Esperando ubicación del técnico',
              kmText: _formatearKm(_infoRuta?.distanceMeters ?? 0),
              timeText: _formatearDuracion(
                _infoRuta?.durationSeconds ?? 0,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MiniInfoChip(
                    icon: Icons.engineering_outlined,
                    label: hayTecnico
                        ? (_seguimiento?.tecnicoNombre ?? 'Técnico')
                        : 'Sin técnico',
                    value: hayTecnico
                        ? _prettyText(_seguimiento?.estadoTecnico)
                        : 'Sin ubicación',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniInfoChip(
                    icon: Icons.assignment_outlined,
                    label: widget.solicitud != null
                        ? 'Solicitud #${widget.solicitud!.id}'
                        : 'Solicitud',
                    value: _prettyText(
                      _seguimiento?.estadoSolicitud ??
                          widget.solicitud?.estado,
                    ),
                  ),
                ),
              ],
            ),
            if (_cargandoRuta || _cargando) ...[
              const SizedBox(height: 10),
              const Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Actualizando seguimiento...',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final realtime = context.watch<SolicitudRealtimeProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _aplicarRealtime(realtime: realtime);
    });

    if (_cargando && _seguimiento == null && widget.solicitud != null) {
      return _buildLoadingState();
    }

    if (!_tieneAlgo) return _buildEmptyState();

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
          _buildRouteSummary(),
          if (_error != null)
            Positioned(
              bottom: 14,
              left: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade600,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MiniInfoChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white10,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFFFACC15),
            size: 17,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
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
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white10,
        ),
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