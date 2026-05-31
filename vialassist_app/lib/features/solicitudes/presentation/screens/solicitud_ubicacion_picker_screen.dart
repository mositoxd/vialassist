import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:vialassist_app/features/solicitudes/data/models/taller_activo_model.dart';
import 'package:vialassist_app/features/solicitudes/data/services/talleres_service.dart';
import 'package:vialassist_app/features/solicitudes/presentation/widgets/lugar_search_widget.dart';
import 'package:vialassist_app/features/tecnicos/data/models/place_search_result.dart';

class SolicitudUbicacionResult {
  final double latitud;
  final double longitud;
  final String direccion;

  SolicitudUbicacionResult({
    required this.latitud,
    required this.longitud,
    required this.direccion,
  });
}

class SolicitudUbicacionPickerScreen extends StatefulWidget {
  final double? initialLat;
  final double? initialLng;
  final String? initialAddress;

  const SolicitudUbicacionPickerScreen({
    super.key,
    this.initialLat,
    this.initialLng,
    this.initialAddress,
  });

  @override
  State<SolicitudUbicacionPickerScreen> createState() =>
      _SolicitudUbicacionPickerScreenState();
}

class _SolicitudUbicacionPickerScreenState
    extends State<SolicitudUbicacionPickerScreen> {
  static const Color _bgColor = Color(0xFF0F172A);
  static const Color _panelColor = Color(0xEE111827);
  static const Color _primaryColor = Color(0xFF2563EB);

  static const LatLng _defaultPosition = LatLng(-17.7833, -63.1821);

  final TalleresService _talleresService = TalleresService();

  GoogleMapController? _mapController;

  LatLng _selectedPosition = _defaultPosition;
  String _direccion = 'Selecciona una ubicación';

  bool _loadingLocation = false;
  bool _loadingAddress = false;
  bool _loadingTalleres = false;

  List<TallerActivoModel> _talleres = [];
  final Map<int, BitmapDescriptor> _tallerIcons = {};

  @override
  void initState() {
    super.initState();

    _crearIconosTalleres();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _listarTalleres();

      if (widget.initialLat != null && widget.initialLng != null) {
        _selectedPosition = LatLng(widget.initialLat!, widget.initialLng!);
        _direccion = widget.initialAddress?.trim().isNotEmpty == true
            ? widget.initialAddress!.trim()
            : 'Ubicación seleccionada';

        await _reverseGeocode(_selectedPosition);
        await _animateTo(_selectedPosition);
      } else {
        await _goToCurrentLocation();
      }
    });
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _crearIconosTalleres() async {
    _tallerIcons[0] = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueAzure,
    );
    _tallerIcons[1] = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueGreen,
    );
    _tallerIcons[2] = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueOrange,
    );
    _tallerIcons[3] = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueViolet,
    );
    _tallerIcons[4] = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueRose,
    );
  }

  Future<void> _listarTalleres() async {
    setState(() => _loadingTalleres = true);

    try {
      final talleres = await _talleresService.listarTalleresActivos();

      if (!mounted) return;

      setState(() {
        _talleres = talleres;
      });
    } catch (_) {
      _showSnack('No se pudieron cargar los talleres disponibles.');
    } finally {
      if (mounted) {
        setState(() => _loadingTalleres = false);
      }
    }
  }

  Future<void> _animateTo(LatLng target) async {
    await _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: target,
          zoom: 16.5,
        ),
      ),
    );
  }

  Future<void> _reverseGeocode(LatLng position) async {
    setState(() => _loadingAddress = true);

    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;

        final address = [
          p.street,
          p.subLocality,
          p.locality,
          p.administrativeArea,
          p.country,
        ].where((e) => e != null && e.trim().isNotEmpty).join(', ');

        setState(() {
          _direccion = address.isNotEmpty ? address : 'Ubicación seleccionada';
        });
      } else {
        setState(() {
          _direccion = 'Ubicación seleccionada';
        });
      }
    } catch (_) {
      setState(() {
        _direccion = 'Ubicación seleccionada';
      });
    } finally {
      if (mounted) {
        setState(() => _loadingAddress = false);
      }
    }
  }

  Future<void> _goToCurrentLocation() async {
    setState(() => _loadingLocation = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showSnack('Activa la ubicación del dispositivo.');
        return;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showSnack('Permiso de ubicación denegado.');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showSnack(
          'Permiso bloqueado. Habilítalo desde ajustes del dispositivo.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final target = LatLng(position.latitude, position.longitude);

      setState(() {
        _selectedPosition = target;
      });

      await _animateTo(target);
      await _reverseGeocode(target);
    } catch (_) {
      _showSnack('Error obteniendo ubicación.');
    } finally {
      if (mounted) {
        setState(() => _loadingLocation = false);
      }
    }
  }

  Future<void> _asignarPuntoDesdeBusqueda(PlaceSearchResult lugar) async {
    final target = LatLng(lugar.lat, lugar.lng);

    setState(() {
      _selectedPosition = target;
      _direccion = lugar.formattedAddress.isNotEmpty
          ? lugar.formattedAddress
          : lugar.displayName;
    });

    await _animateTo(target);
    await _reverseGeocode(target);
  }

  Future<void> _onMapTap(LatLng position) async {
    setState(() {
      _selectedPosition = position;
    });

    await _reverseGeocode(position);
  }

  void _confirmar() {
    Navigator.pop(
      context,
      SolicitudUbicacionResult(
        latitud: _selectedPosition.latitude,
        longitud: _selectedPosition.longitude,
        direccion: _direccion,
      ),
    );
  }

  void _showSnack(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Set<Marker> _markers() {
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('selected_location'),
        position: _selectedPosition,
        draggable: true,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: const InfoWindow(
          title: 'Tu ubicación seleccionada',
          snippet: 'Aquí se enviará la solicitud',
        ),
        onDragEnd: (position) async {
          setState(() {
            _selectedPosition = position;
          });

          await _reverseGeocode(position);
        },
      ),
    };

    for (int i = 0; i < _talleres.length; i++) {
      final taller = _talleres[i];

      if (!taller.tieneUbicacionValida) continue;

      markers.add(
        Marker(
          markerId: MarkerId('taller_${taller.id}'),
          position: LatLng(taller.latitud!, taller.longitud!),
          icon: _tallerIcons[i % _tallerIcons.length] ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: InfoWindow(
            title: taller.nombre,
            snippet: taller.direccionTaller?.trim().isNotEmpty == true
                ? taller.direccionTaller
                : 'Taller disponible',
          ),
          onTap: () => _mostrarDetalleTaller(taller),
        ),
      );
    }

    return markers;
  }

  void _mostrarDetalleTaller(TallerActivoModel taller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: _primaryColor.withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.car_repair_outlined,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      taller.nombre,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if ((taller.descripcion ?? '').trim().isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    taller.descripcion!,
                    style: const TextStyle(
                      color: Colors.white70,
                      height: 1.35,
                    ),
                  ),
                ),
              if ((taller.descripcion ?? '').trim().isNotEmpty)
                const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: Colors.white70,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      taller.direccionTaller?.trim().isNotEmpty == true
                          ? taller.direccionTaller!
                          : 'Sin dirección registrada',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.radar_outlined,
                    color: Colors.white70,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Cobertura: ${taller.radioCoberturaKm} km',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.groups_2_outlined,
                    color: Colors.white70,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Capacidad: ${taller.capacidadAtencion}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _animateTo(LatLng(taller.latitud!, taller.longitud!));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('Ver en el mapa'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopSearch() {
    return Positioned(
      top: 54,
      left: 16,
      right: 16,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.58),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: LugarSearchWidget(
              onLugarSeleccionado: _asignarPuntoDesdeBusqueda,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHint() {
    return Positioned(
      top: 122,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xCC0F172A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withOpacity(0.08),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.touch_app_outlined, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _loadingTalleres
                    ? 'Cargando talleres disponibles en el mapa...'
                    : 'Busca una dirección, toca el mapa o revisa talleres cercanos.',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            if (_loadingTalleres)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTalleresCounter() {
    return Positioned(
      top: 186,
      left: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.62),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.car_repair_outlined,
              color: Colors.white,
              size: 17,
            ),
            const SizedBox(width: 7),
            Text(
              '${_talleres.length} talleres',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 24,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _panelColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.place_outlined, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _loadingAddress ? 'Obteniendo dirección...' : _direccion,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Lat: ${_selectedPosition.latitude.toStringAsFixed(6)} | Lng: ${_selectedPosition.longitude.toStringAsFixed(6)}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12.5,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _loadingLocation ? null : _goToCurrentLocation,
                    icon: _loadingLocation
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.my_location_outlined),
                    label: Text(
                      _loadingLocation ? 'Ubicando...' : 'Mi ubicación',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withOpacity(0.25),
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
                    onPressed: _confirmar,
                    icon: const Icon(Icons.check),
                    label: const Text('Usar esta'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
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
      ),
    );
  }

  Future<void> _fitAllMarkers() async {
    final points = <LatLng>[
      _selectedPosition,
      ..._talleres
          .where((t) => t.tieneUbicacionValida)
          .map((t) => LatLng(t.latitud!, t.longitud!)),
    ];

    if (points.length < 2) {
      await _animateTo(_selectedPosition);
      return;
    }

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final p in points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    await _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        80,
      ),
    );
  }

  Widget _buildFitMarkersButton() {
    return Positioned(
      right: 16,
      top: 186,
      child: FloatingActionButton.small(
        heroTag: 'fit_talleres',
        backgroundColor: Colors.black.withOpacity(0.72),
        foregroundColor: Colors.white,
        onPressed: _fitAllMarkers,
        child: const Icon(Icons.zoom_out_map_rounded),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _selectedPosition,
              zoom: 15.5,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: true,
            markers: _markers(),
            onMapCreated: (controller) async {
              _mapController = controller;
              await _animateTo(_selectedPosition);
            },
            onTap: _onMapTap,
            onLongPress: _onMapTap,
          ),
          _buildTopSearch(),
          _buildHint(),
          _buildTalleresCounter(),
          _buildFitMarkersButton(),
          _buildBottomPanel(),
        ],
      ),
    );
  }
}