import 'package:flutter/material.dart';
import 'package:vialassist_app/features/solicitudes/data/models/solicitud_model.dart';
import 'package:vialassist_app/features/tecnicos/data/models/actualizar_asignacion_tecnico_request_model.dart';
import 'package:vialassist_app/features/tecnicos/data/services/tecnico_asignaciones_service.dart';

Future<bool?> showTecnicoActualizarEstadoModal({
  required BuildContext context,
  required SolicitudModel solicitud,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (_) => TecnicoActualizarEstadoModal(
      solicitud: solicitud,
    ),
  );
}

class TecnicoActualizarEstadoModal extends StatefulWidget {
  final SolicitudModel solicitud;

  const TecnicoActualizarEstadoModal({
    super.key,
    required this.solicitud,
  });

  @override
  State<TecnicoActualizarEstadoModal> createState() =>
      _TecnicoActualizarEstadoModalState();
}

class _TecnicoActualizarEstadoModalState
    extends State<TecnicoActualizarEstadoModal> {
  final TecnicoAsignacionesService _service = TecnicoAsignacionesService();

  late final TextEditingController _observacionController;
  late final TextEditingController _tiempoController;

  bool _guardando = false;
  late String _estadoSeleccionado;

  @override
  void initState() {
    super.initState();

    final estadosPermitidos = _obtenerEstadosPermitidos(_estadoActual);
    _estadoSeleccionado =
        estadosPermitidos.isNotEmpty ? estadosPermitidos.first : '';

    _observacionController = TextEditingController();
    _tiempoController = TextEditingController(
      text: _debeMostrarCampoTiempo
          ? (widget.solicitud.asignacionTecnico?.tiempoEstimadoMin?.toString() ??
              '')
          : '',
    );
  }

  @override
  void dispose() {
    _observacionController.dispose();
    _tiempoController.dispose();
    super.dispose();
  }

  String get _estadoActual =>
      widget.solicitud.asignacionTecnico?.estado ?? '';

  bool get _debeMostrarCampoTiempo => _estadoSeleccionado == 'en_camino';

  List<String> _obtenerEstadosPermitidos(String estadoActual) {
    switch (estadoActual) {
      case 'asignado':
        return ['en_camino', 'cancelado'];
      case 'en_camino':
        return ['llego_al_cliente', 'cancelado'];
      case 'llego_al_cliente':
        return ['en_diagnostico', 'cancelado'];
      case 'en_diagnostico':
        return ['en_reparacion', 'cancelado'];
      case 'en_reparacion':
        return ['finalizado', 'cancelado'];
      default:
        return [];
    }
  }

  String _formatEstado(String? estado) {
    if (estado == null || estado.isEmpty) return 'Sin estado';

    return estado
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  InputDecoration _lightInputDecoration(String label, {String? hintText}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      labelStyle: const TextStyle(
        color: Colors.black54,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: const TextStyle(color: Colors.black38),
      filled: true,
      fillColor: const Color(0xFFF3F4F6),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.black, width: 1.2),
      ),
    );
  }

  void _mostrarSnack(String mensaje, {Color? color}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: color ?? const Color(0xFF1E293B),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  Future<void> _guardar() async {
    if (_guardando) return;

    final String observacion = _observacionController.text.trim();
    final String tiempoTexto = _tiempoController.text.trim();

    int? tiempoEstimadoMin;
    if (_debeMostrarCampoTiempo) {
      tiempoEstimadoMin = tiempoTexto.isEmpty ? null : int.tryParse(tiempoTexto);

      if (tiempoTexto.isNotEmpty && tiempoEstimadoMin == null) {
        _mostrarSnack(
          'Ingresa un tiempo válido en minutos.',
          color: Colors.red.shade600,
        );
        return;
      }

      if (tiempoEstimadoMin != null && tiempoEstimadoMin <= 0) {
        _mostrarSnack(
          'El tiempo debe ser mayor a 0.',
          color: Colors.red.shade600,
        );
        return;
      }
    }

    setState(() => _guardando = true);

    try {
      await _service.actualizarEstadoAsignacionTecnico(
        widget.solicitud.id,
        ActualizarAsignacionTecnicoRequestModel(
          estado: _estadoSeleccionado,
          observacion: observacion.isEmpty ? null : observacion,
          tiempoEstimadoMin: _debeMostrarCampoTiempo ? tiempoEstimadoMin : null,
        ),
      );

      if (!mounted) return;

      Navigator.of(context).pop(true);

      _mostrarSnack(
        'Estado actualizado correctamente',
        color: Colors.black,
      );
    } catch (e) {
      if (!mounted) return;

      _mostrarSnack(
        'Error al actualizar estado: $e',
        color: Colors.red.shade600,
      );

      setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estadosPermitidos = _obtenerEstadosPermitidos(_estadoActual);

    if (estadosPermitidos.isEmpty) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.info_outline,
                size: 42,
                color: Colors.black,
              ),
              const SizedBox(height: 14),
              const Text(
                'No se puede actualizar',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Esta asignación ya no permite más cambios de estado.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Cerrar'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 24,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.14),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.sync_alt_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Actualizar estado',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _guardando
                        ? null
                        : () => Navigator.of(context).pop(false),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF3F4F6),
                    ),
                    icon: const Icon(Icons.close, color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F7F8),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Solicitud #${widget.solicitud.id}',
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Estado actual: ${_formatEstado(_estadoActual)}',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _estadoSeleccionado,
                decoration: _lightInputDecoration('Nuevo estado'),
                items: estadosPermitidos
                    .map(
                      (estado) => DropdownMenuItem<String>(
                        value: estado,
                        child: Text(
                          _formatEstado(estado),
                          style: const TextStyle(color: Colors.black),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _guardando
                    ? null
                    : (value) {
                        if (value == null) return;
                        setState(() {
                          _estadoSeleccionado = value;

                          if (!_debeMostrarCampoTiempo) {
                            _tiempoController.clear();
                          }
                        });
                      },
              ),
              const SizedBox(height: 14),
              if (_debeMostrarCampoTiempo) ...[
                TextField(
                  controller: _tiempoController,
                  enabled: !_guardando,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.black),
                  decoration: _lightInputDecoration(
                    'Tiempo estimado de llegada (min)',
                    hintText: 'Ej: 20',
                  ),
                ),
                const SizedBox(height: 14),
              ],
              TextField(
                controller: _observacionController,
                enabled: !_guardando,
                maxLines: 4,
                style: const TextStyle(color: Colors.black),
                decoration: _lightInputDecoration(
                  'Observación',
                  hintText: 'Escribe detalles del diagnóstico o reparación',
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _guardando
                          ? null
                          : () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black,
                        side: BorderSide(
                          color: Colors.black.withOpacity(0.12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Cancelar',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _guardando ? null : _guardar,
                      icon: _guardando
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        _guardando ? 'Guardando...' : 'Guardar',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}