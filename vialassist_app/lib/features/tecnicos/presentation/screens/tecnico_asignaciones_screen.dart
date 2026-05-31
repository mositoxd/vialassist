import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vialassist_app/core/constants/api_routes.dart';
import 'package:vialassist_app/features/solicitudes/data/models/solicitud_model.dart';
import 'package:vialassist_app/features/tecnicos/data/services/tecnico_asignaciones_service.dart';
import 'package:vialassist_app/features/tecnicos/presentation/widgets/tecnico_actualizar_estado_modal.dart';
import 'package:vialassist_app/features/tecnicos/presentation/widgets/tecnico_solicitud_detalle_modal.dart';

class TecnicoAsignacionesScreen extends StatefulWidget {
  const TecnicoAsignacionesScreen({super.key});

  @override
  State<TecnicoAsignacionesScreen> createState() =>
      _TecnicoAsignacionesScreenState();
}

class _TecnicoAsignacionesScreenState extends State<TecnicoAsignacionesScreen> {
  final TecnicoAsignacionesService _service = TecnicoAsignacionesService();

  bool _isLoading = true;
  bool _abriendoModal = false;
  String? _error;
  List<SolicitudModel> _asignaciones = [];

  static const List<String> _estadosAsignacionTecnicoValidos = [
    'asignado',
    'en_camino',
    'llego_al_cliente',
    'en_diagnostico',
    'en_reparacion',
    'finalizado',
    'cancelado',
  ];

  String _filtroSeleccionado = 'todos';

  @override
  void initState() {
    super.initState();
    _loadAsignaciones();
  }

  Future<void> _loadAsignaciones({bool mostrarCarga = true}) async {
    if (mostrarCarga) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final data = await _service.getMisAsignaciones();

      if (!mounted) return;

      setState(() {
        _asignaciones = data;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Error al cargar asignaciones: $e';
        _isLoading = false;
      });
    }
  }

Future<void> _openDetalleModal(SolicitudModel solicitud) async {
  if (_abriendoModal) return;

  print('🧠 ID solicitud: ${solicitud.id}');
  print('🚀 URL que debería llamarse: ${ApiRoutes.asignacionTecnicoPorSolicitud(solicitud.id)}');

  setState(() {
    _abriendoModal = true;
  });

  try {
    final solicitudCompleta =
        await _service.getAsignacionBySolicitudId(solicitud.id);

    if (!mounted) return;

    await showTecnicoSolicitudDetalleModal(
      context: context,
      solicitud: solicitudCompleta,
    );
  } catch (e) {
    print('❌ ERROR en detalle: $e');

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error al cargar el detalle: $e'),
        backgroundColor: Colors.red,
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        _abriendoModal = false;
      });
    }

    await _loadAsignaciones(mostrarCarga: false);
  }
}

  Future<void> _openActualizarEstadoModal(SolicitudModel solicitud) async {
    if (_abriendoModal) return;
    _abriendoModal = true;

    final actualizado = await showTecnicoActualizarEstadoModal(
      context: context,
      solicitud: solicitud,
    );

    _abriendoModal = false;

    if (actualizado == true) {
      await _loadAsignaciones(mostrarCarga: false);
    }
  }

  List<SolicitudModel> get _asignacionesFiltradas {
    if (_filtroSeleccionado == 'todos') {
      return _asignaciones;
    }

    return _asignaciones.where((item) {
      final estado = item.asignacionTecnico?.estado ?? '';
      return estado == _filtroSeleccionado;
    }).toList();
  }

  String _formatEstado(String? estado) {
    if (estado == null || estado.isEmpty) return 'Sin estado';

    return estado
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  String _formatFecha(DateTime? fecha) {
    if (fecha == null) return '—';
    return DateFormat('dd/MM/yyyy HH:mm').format(fecha.toLocal());
  }

  Color _getEstadoBgColor(String? estado) {
    switch (estado) {
      case 'asignado':
        return Colors.blue.shade50;
      case 'en_camino':
        return Colors.orange.shade50;
      case 'llego_al_cliente':
        return Colors.deepOrange.shade50;
      case 'en_diagnostico':
        return Colors.purple.shade50;
      case 'en_reparacion':
        return Colors.amber.shade50;
      case 'finalizado':
        return Colors.green.shade50;
      case 'cancelado':
        return Colors.red.shade50;
      default:
        return Colors.grey.shade100;
    }
  }

  Color _getEstadoTextColor(String? estado) {
    switch (estado) {
      case 'asignado':
        return Colors.blue.shade700;
      case 'en_camino':
        return Colors.orange.shade800;
      case 'llego_al_cliente':
        return Colors.deepOrange.shade700;
      case 'en_diagnostico':
        return Colors.purple.shade700;
      case 'en_reparacion':
        return Colors.amber.shade900;
      case 'finalizado':
        return Colors.green.shade700;
      case 'cancelado':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  IconData _getEstadoIcon(String? estado) {
    switch (estado) {
      case 'asignado':
        return Icons.assignment_ind_outlined;
      case 'en_camino':
        return Icons.directions_car_outlined;
      case 'llego_al_cliente':
        return Icons.location_on_outlined;
      case 'en_diagnostico':
        return Icons.search_outlined;
      case 'en_reparacion':
        return Icons.build_outlined;
      case 'finalizado':
        return Icons.check_circle_outline;
      case 'cancelado':
        return Icons.cancel_outlined;
      default:
        return Icons.info_outline;
    }
  }

  Widget _buildStateBox({
    required IconData icon,
    required String title,
    required String subtitle,
    Color iconColor = Colors.black,
    VoidCallback? onRetry,
  }) {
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
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 54, color: iconColor),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFiltros() {
    final opciones = ['todos', ..._estadosAsignacionTecnicoValidos];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Filtrar asignaciones',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
              IconButton(
                onPressed: _loadAsignaciones,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                ),
                icon: const Icon(Icons.refresh, color: Colors.black),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${_asignacionesFiltradas.length} resultados',
            style: const TextStyle(
              fontSize: 13.5,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: opciones.map((estado) {
                final isSelected = _filtroSeleccionado == estado;

                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: ChoiceChip(
                    label: Text(
                      estado == 'todos' ? 'Todos' : _formatEstado(estado),
                    ),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() {
                        _filtroSeleccionado = estado;
                      });
                    },
                    selectedColor: Colors.black,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w700,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? Colors.black
                          : Colors.black.withOpacity(0.08),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(SolicitudModel item) {
    final asignacion = item.asignacionTecnico;
    final estadoTecnico = asignacion?.estado ?? 'sin_estado';
    final estadoBg = _getEstadoBgColor(estadoTecnico);
    final estadoText = _getEstadoTextColor(estadoTecnico);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.support_agent_outlined,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Solicitud #${item.id}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.titulo?.isNotEmpty == true
                          ? item.titulo!
                          : 'Solicitud de asistencia vial',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => _openDetalleModal(item),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.visibility_outlined,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: estadoBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _getEstadoIcon(estadoTecnico),
                        size: 16,
                        color: estadoText,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          _formatEstado(estadoTecnico),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: estadoText,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if ((item.descripcion ?? '').isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F8),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                item.descripcion!,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.black.withOpacity(0.04),
              ),
            ),
            child: Column(
              children: [
                _metaRow(
                  Icons.build_circle_outlined,
                  'Problema',
                  item.tipoProblemaReportado ?? 'No especificado',
                ),
                const SizedBox(height: 12),
                _metaRow(
                  Icons.priority_high,
                  'Urgencia',
                  item.nivelUrgenciaReportado ?? 'No especificada',
                ),
                const SizedBox(height: 12),
                _metaRow(
                  Icons.route_outlined,
                  'Estado solicitud',
                  _formatEstado(item.estado),
                ),
                const SizedBox(height: 12),
                _metaRow(
                  Icons.timer_outlined,
                  'Tiempo estimado',
                  asignacion?.tiempoEstimadoMin != null
                      ? '${asignacion!.tiempoEstimadoMin} min'
                      : '—',
                ),
                const SizedBox(height: 12),
                _metaRow(
                  Icons.schedule_outlined,
                  'Asignado',
                  _formatFecha(asignacion?.fechaAsignacion),
                ),
                const SizedBox(height: 12),
                _metaRow(
                  Icons.location_on_outlined,
                  'Dirección',
                  item.direccionReferencia ?? 'No registrada',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openDetalleModal(item),
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('Ver detalle'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: BorderSide(color: Colors.black.withOpacity(0.10)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openActualizarEstadoModal(item),
                  icon: const Icon(Icons.sync_alt_rounded),
                  label: const Text('Actualizar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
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
    );
  }

  Widget _metaRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 8),
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListaFiltrada() {
    final lista = _asignacionesFiltradas;

    if (lista.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          SafeArea(
            bottom: false,
            child: _buildFiltros(),
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.55,
            child: _buildStateBox(
              icon: Icons.filter_alt_off_outlined,
              title: 'No hay resultados',
              subtitle: 'No existen asignaciones para el filtro seleccionado.',
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        SafeArea(
          bottom: false,
          child: _buildFiltros(),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: lista.map((item) => _buildCard(item)).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.black),
      );
    }

    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.72,
            child: _buildStateBox(
              icon: Icons.error_outline,
              title: 'No se pudieron cargar las asignaciones',
              subtitle: _error!,
              iconColor: Colors.red,
              onRetry: _loadAsignaciones,
            ),
          ),
        ],
      );
    }

    if (_asignaciones.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          SafeArea(
            bottom: false,
            child: _buildFiltros(),
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.55,
            child: _buildStateBox(
              icon: Icons.assignment_outlined,
              title: 'No tienes asignaciones',
              subtitle:
                  'Cuando un taller te asigne solicitudes, aparecerán aquí.',
            ),
          ),
        ],
      );
    }

    return _buildListaFiltrada();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      body: RefreshIndicator(
        onRefresh: () => _loadAsignaciones(mostrarCarga: false),
        color: Colors.black,
        child: _buildContent(),
      ),
    );
  }
}