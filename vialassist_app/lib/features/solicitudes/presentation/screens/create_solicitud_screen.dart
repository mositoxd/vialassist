import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vialassist_app/features/solicitudes/presentation/widgets/solicitud_audio_recorder_widget.dart';

import '../../../vehiculos/data/models/vehiculo_model.dart';
import '../../../vehiculos/data/services/vehiculo_service.dart';
import '../../data/models/solicitud_create_request_model.dart';
import '../../data/models/solicitud_evidencia_local_model.dart';
import '../../data/services/solicitud_service.dart';
import '../widgets/solicitud_images_picker_widget.dart';
import 'solicitud_ubicacion_picker_screen.dart';

class CrearSolicitudScreen extends StatefulWidget {
  const CrearSolicitudScreen({super.key});

  @override
  State<CrearSolicitudScreen> createState() => _CrearSolicitudScreenState();
}

class _CrearSolicitudScreenState extends State<CrearSolicitudScreen> {
  final _formKey = GlobalKey<FormState>();

  final VehiculoService _vehiculoService = VehiculoService();
  final SolicitudService _solicitudService = SolicitudService();

  bool _loadingVehiculos = true;
  bool _sending = false;
  bool _loadingUbicacion = false;

  List<VehiculoModel> _vehiculos = [];
  VehiculoModel? _vehiculoSeleccionado;

  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();
  final TextEditingController _direccionController = TextEditingController();
  final TextEditingController _textoAdicionalController =
      TextEditingController();

  double? _latitud;
  double? _longitud;

  List<File> _imagenesSeleccionadas = [];
  List<File> _audiosSeleccionados = [];

  @override
  void initState() {
    super.initState();
    _loadVehiculos();
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _direccionController.dispose();
    _textoAdicionalController.dispose();
    super.dispose();
  }

  String _cleanErrorMessage(dynamic error) {
    final raw = error.toString().trim();

    if (raw.isEmpty) {
      return 'Ocurrió un error inesperado.';
    }

    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }

    return raw;
  }

  void _showErrorSnack(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  Future<void> _showErrorDialog(String message) async {
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 28,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'No se pudo crear la solicitud',
                softWrap: true,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 320,
            maxHeight: 260,
          ),
          child: SingleChildScrollView(
            child: Text(
              message,
              style: const TextStyle(
                height: 1.4,
                fontSize: 16,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  Future<void> _loadVehiculos() async {
    setState(() {
      _loadingVehiculos = true;
    });

    try {
      final data = await _vehiculoService.getMisVehiculos();

      if (!mounted) return;

      setState(() {
        _vehiculos = data.where((v) => v.activo).toList();
        if (_vehiculos.isNotEmpty) {
          _vehiculoSeleccionado = _vehiculos.first;
        }
        _loadingVehiculos = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadingVehiculos = false;
      });

      _showErrorSnack('Error cargando vehículos: ${_cleanErrorMessage(e)}');
    }
  }

  Future<String> _obtenerDireccion(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;

        return [
          p.street,
          p.subLocality,
          p.locality,
          p.administrativeArea,
          p.country,
        ].where((e) => e != null && e.trim().isNotEmpty).join(', ');
      }
    } catch (_) {}

    return 'Ubicación seleccionada';
  }

  Future<void> _obtenerUbicacionActual() async {
    try {
      setState(() {
        _loadingUbicacion = true;
      });

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showErrorSnack('Activa la ubicación del dispositivo para continuar');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showErrorSnack('Permiso de ubicación denegado');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showErrorSnack(
          'El permiso de ubicación fue bloqueado. Habilítalo desde ajustes.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final direccion = await _obtenerDireccion(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        _latitud = position.latitude;
        _longitud = position.longitude;
        _direccionController.text = direccion;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.black,
          content: Text(
            'Ubicación y dirección obtenidas correctamente',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    } catch (e) {
      _showErrorSnack('Error obteniendo ubicación: ${_cleanErrorMessage(e)}');
    } finally {
      if (mounted) {
        setState(() {
          _loadingUbicacion = false;
        });
      }
    }
  }

  Future<void> _seleccionarUbicacionEnMapa() async {
    final result = await Navigator.push<SolicitudUbicacionResult>(
      context,
      MaterialPageRoute(
        builder: (_) => SolicitudUbicacionPickerScreen(
          initialLat: _latitud,
          initialLng: _longitud,
          initialAddress: _direccionController.text.trim(),
        ),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      _latitud = result.latitud;
      _longitud = result.longitud;
      _direccionController.text = result.direccion;
    });
  }

  Future<void> _validateSelectedFiles() async {
    for (final file in _imagenesSeleccionadas) {
      if (!await file.exists()) {
        throw Exception(
          'Una de las imágenes seleccionadas ya no existe. Vuelve a cargarla.',
        );
      }
    }

    for (final file in _audiosSeleccionados) {
      if (!await file.exists()) {
        throw Exception(
          'Uno de los audios seleccionados ya no existe. Vuelve a grabarlo.',
        );
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_vehiculoSeleccionado == null) {
      _showErrorSnack('Selecciona un vehículo');
      return;
    }

    if (_latitud == null || _longitud == null) {
      _showErrorSnack('Debes seleccionar la ubicación en el mapa');
      return;
    }

    setState(() {
      _sending = true;
    });

    try {
      await _validateSelectedFiles();

      final request = SolicitudCreateRequestModel(
        vehiculoId: _vehiculoSeleccionado!.id,
        titulo: _tituloController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        latitud: _latitud!,
        longitud: _longitud!,
        direccionReferencia: _direccionController.text.trim(),
        tipoProblemaReportado: null,
        nivelUrgenciaReportado: null,
        textoAdicional: _textoAdicionalController.text.trim(),
        imagenes: _imagenesSeleccionadas
            .map(
              (file) => SolicitudEvidenciaLocalModel(
                file: file,
                tipo: 'imagen',
              ),
            )
            .toList(),
        audios: _audiosSeleccionados
            .map(
              (file) => SolicitudEvidenciaLocalModel(
                file: file,
                tipo: 'audio',
              ),
            )
            .toList(),
      );

      final solicitudCreada = await _solicitudService.createSolicitud(request);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'Solicitud creada correctamente',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );

      Navigator.pop(context, solicitudCreada);
    } catch (e) {
      final message = _cleanErrorMessage(e);

      _showErrorSnack(message);
      await _showErrorDialog(message);
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
        });
      }
    }
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.black87),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildCard({required Widget child}) {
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
      child: child,
    );
  }

  Widget _buildIaInfoBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.smart_toy_outlined,
            color: Colors.black87,
            size: 20,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'El tipo de problema y el nivel de urgencia serán detectados automáticamente por el sistema según la información enviada.',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: Colors.black54,
        fontWeight: FontWeight.w500,
      ),
      filled: true,
      fillColor: const Color(0xFFF1F3F5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.black, width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Crear solicitud'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _loadingVehiculos
          ? const Center(
              child: CircularProgressIndicator(color: Colors.black),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  _buildSectionTitle(
                    'Datos de la emergencia',
                    Icons.warning_amber_rounded,
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      children: [
                        DropdownButtonFormField<VehiculoModel>(
                          value: _vehiculoSeleccionado,
                          dropdownColor: Colors.white,
                          iconEnabledColor: Colors.black,
                          decoration: _inputDecoration('Vehículo'),
                          style: const TextStyle(color: Colors.black),
                          items: _vehiculos.map((v) {
                            return DropdownMenuItem<VehiculoModel>(
                              value: v,
                              child: Text(
                                '${v.marca} ${v.modelo} - ${v.placa}',
                                style: const TextStyle(color: Colors.black),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _vehiculoSeleccionado = value;
                            });
                          },
                          validator: (value) =>
                              value == null ? 'Selecciona un vehículo' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _tituloController,
                          style: const TextStyle(color: Colors.black),
                          decoration: _inputDecoration('Título'),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Ingresa un título';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _descripcionController,
                          style: const TextStyle(color: Colors.black),
                          maxLines: 3,
                          decoration: _inputDecoration('Descripción'),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Ingresa una descripción';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildIaInfoBox(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildSectionTitle('Ubicación', Icons.location_on_outlined),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _direccionController,
                          readOnly: true,
                          style: const TextStyle(color: Colors.black),
                          decoration:
                              _inputDecoration('Referencia de dirección'),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _latitud != null && _longitud != null
                                    ? 'Lat: ${_latitud!.toStringAsFixed(6)} | Lng: ${_longitud!.toStringAsFixed(6)}'
                                    : 'Aún no seleccionaste ubicación',
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: _seleccionarUbicacionEnMapa,
                              icon: const Icon(Icons.map_outlined),
                              label: Text(
                                _latitud != null && _longitud != null
                                    ? 'Cambiar ubicación'
                                    : 'Elegir en mapa',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildSectionTitle(
                    'Evidencias',
                    Icons.perm_media_outlined,
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      children: [
                        SolicitudImagesPickerWidget(
                          onChanged: (images) {
                            setState(() {
                              _imagenesSeleccionadas = List<File>.from(images);
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        SolicitudAudioRecorderWidget(
                          onChanged: (audios) {
                            setState(() {
                              _audiosSeleccionados = List<File>.from(audios);
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _textoAdicionalController,
                          style: const TextStyle(color: Colors.black),
                          maxLines: 3,
                          decoration: _inputDecoration('Texto adicional'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _sending ? null : _submit,
                      icon: _sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send),
                      label:
                          Text(_sending ? 'Enviando...' : 'Enviar solicitud'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.black54,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}