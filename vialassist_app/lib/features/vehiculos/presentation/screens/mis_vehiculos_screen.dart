import 'package:flutter/material.dart';

import '../../data/models/vehiculo_model.dart';
import '../../data/services/vehiculo_service.dart';
import '../widgets/vehiculo_actions_modal.dart';
import '../widgets/vehiculo_form_modal.dart';

class MisVehiculosScreen extends StatefulWidget {
  const MisVehiculosScreen({super.key});

  @override
  State<MisVehiculosScreen> createState() => _MisVehiculosScreenState();
}

class _MisVehiculosScreenState extends State<MisVehiculosScreen> {
  final VehiculoService _vehiculoService = VehiculoService();

  bool _isLoading = true;
  List<VehiculoModel> _vehiculos = [];
  List<VehiculoModel> _vehiculosFiltrados = [];

  String? _filtroTipo;
  bool? _filtroActivo;

  @override
  void initState() {
    super.initState();
    _loadVehiculos();
  }

  Future<void> _loadVehiculos() async {
    setState(() => _isLoading = true);

    try {
      final data = await _vehiculoService.getMisVehiculos();

      if (!mounted) return;

      setState(() {
        _vehiculos = data;
        _vehiculosFiltrados = data;
        _isLoading = false;
      });

      _aplicarFiltros();
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar vehículos: $e')),
      );
    }
  }

  void _aplicarFiltros() {
    List<VehiculoModel> resultado = List.from(_vehiculos);

    if (_filtroTipo != null) {
      resultado = resultado.where((v) {
        return v.tipoVehiculo?.nombre == _filtroTipo;
      }).toList();
    }

    if (_filtroActivo != null) {
      resultado = resultado.where((v) {
        return v.activo == _filtroActivo;
      }).toList();
    }

    setState(() {
      _vehiculosFiltrados = resultado;
    });
  }

  void _limpiarFiltros() {
    setState(() {
      _filtroTipo = null;
      _filtroActivo = null;
      _vehiculosFiltrados = _vehiculos;
    });
  }

  InputDecoration _filtroDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.black, width: 1.1),
      ),
    );
  }

  Widget _buildFiltros() {
    final tipos = _vehiculos
        .map((v) => v.tipoVehiculo?.nombre)
        .whereType<String>()
        .toSet()
        .toList()
      ..sort();

    return Container(
      margin: const EdgeInsets.fromLTRB(18, 10, 18, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _filtroTipo,
                  isExpanded: true,
                  hint: const Text('Filtrar por tipo'),
                  items: tipos.map((tipo) {
                    return DropdownMenuItem<String>(
                      value: tipo,
                      child: Text(tipo),
                    );
                  }).toList(),
                  onChanged: (value) {
                    _filtroTipo = value;
                    _aplicarFiltros();
                  },
                  decoration: _filtroDecoration(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<bool>(
                  value: _filtroActivo,
                  isExpanded: true,
                  hint: const Text('Filtrar por estado'),
                  items: const [
                    DropdownMenuItem<bool>(
                      value: true,
                      child: Text('Activo'),
                    ),
                    DropdownMenuItem<bool>(
                      value: false,
                      child: Text('Inactivo'),
                    ),
                  ],
                  onChanged: (value) {
                    _filtroActivo = value;
                    _aplicarFiltros();
                  },
                  decoration: _filtroDecoration(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _limpiarFiltros,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Limpiar filtros'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _abrirCrearVehiculo() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const VehiculoFormModal(),
    );

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vehículo creado correctamente')),
      );
      await _loadVehiculos();
    }
  }

  Future<void> _abrirEditarVehiculo(VehiculoModel vehiculo) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => VehiculoFormModal(vehiculo: vehiculo),
    );

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vehículo actualizado correctamente')),
      );
      await _loadVehiculos();
    }
  }

  Future<void> _inactivarVehiculo(VehiculoModel vehiculo) async {
    try {
      await _vehiculoService.inactivarVehiculo(vehiculo.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vehículo ${vehiculo.placa} inactivado')),
      );

      await _loadVehiculos();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al inactivar vehículo: $e')),
      );
    }
  }

  void _mostrarOpcionesVehiculo(VehiculoModel vehiculo) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return VehiculoActionsModal(
          vehiculo: vehiculo,
          onEdit: () {
            Navigator.pop(context);
            _abrirEditarVehiculo(vehiculo);
          },
          onInactivate: () async {
            Navigator.pop(context);
            await _inactivarVehiculo(vehiculo);
          },
        );
      },
    );
  }

  Widget _buildVehiculoCard(VehiculoModel vehiculo) {
    final tipoNombre = vehiculo.tipoVehiculo?.nombre ?? 'Sin tipo';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: vehiculo.activo ? Colors.black : Colors.grey.shade400,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.directions_car_filled_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${vehiculo.marca} ${vehiculo.modelo}',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Placa: ${vehiculo.placa}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Tipo: $tipoNombre',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
                if (vehiculo.color != null || vehiculo.anio != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Color: ${vehiculo.color ?? "-"}  •  Año: ${vehiculo.anio ?? "-"}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Colors.black45,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: vehiculo.activo ? Colors.green : Colors.red,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  vehiculo.activo ? 'Activo' : 'Inactivo',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              IconButton(
                onPressed: () => _mostrarOpcionesVehiculo(vehiculo),
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.directions_car_outlined,
              size: 82,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Aún no tienes vehículos registrados',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Agrega tu primer vehículo para poder usarlo al reportar emergencias.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _abrirCrearVehiculo,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Agregar vehículo'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.filter_alt_off_outlined,
              size: 72,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 14),
            const Text(
              'No hay vehículos con esos filtros',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Prueba cambiando el tipo o el estado seleccionado.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: _limpiarFiltros,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.black,
                side: const BorderSide(color: Colors.black12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Limpiar filtros'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hayVehiculos = _vehiculos.isNotEmpty;
    final hayResultados = _vehiculosFiltrados.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Mis vehículos'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirCrearVehiculo,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.black),
              )
            : RefreshIndicator(
                onRefresh: _loadVehiculos,
                color: Colors.black,
                child: !hayVehiculos
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: _buildEmptyState(),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          _buildFiltros(),
                          Expanded(
                            child: !hayResultados
                                ? ListView(
                                    physics: const AlwaysScrollableScrollPhysics(),
                                    children: [
                                      SizedBox(
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.55,
                                        child: _buildNoResultsState(),
                                      ),
                                    ],
                                  )
                                : ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.fromLTRB(
                                        18, 0, 18, 90),
                                    itemCount: _vehiculosFiltrados.length,
                                    itemBuilder: (context, index) {
                                      final vehiculo =
                                          _vehiculosFiltrados[index];
                                      return _buildVehiculoCard(vehiculo);
                                    },
                                  ),
                          ),
                        ],
                      ),
              ),
      ),
    );
  }
}