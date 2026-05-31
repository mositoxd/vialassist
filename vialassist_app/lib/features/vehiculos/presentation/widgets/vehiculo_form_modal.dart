import 'package:flutter/material.dart';

import '../../data/models/tipo_vehiculo_model.dart';
import '../../data/models/vehiculo_create_request_model.dart';
import '../../data/models/vehiculo_model.dart';
import '../../data/models/vehiculo_update_request_model.dart';
import '../../data/services/vehiculo_service.dart';

class VehiculoFormModal extends StatefulWidget {
  final VehiculoModel? vehiculo;

  const VehiculoFormModal({
    super.key,
    this.vehiculo,
  });

  bool get isEdit => vehiculo != null;

  @override
  State<VehiculoFormModal> createState() => _VehiculoFormModalState();
}

class _VehiculoFormModalState extends State<VehiculoFormModal> {
  final _formKey = GlobalKey<FormState>();
  final VehiculoService _vehiculoService = VehiculoService();

  final _marcaController = TextEditingController();
  final _modeloController = TextEditingController();
  final _placaController = TextEditingController();
  final _colorController = TextEditingController();
  final _anioController = TextEditingController();

  bool _isLoadingTipos = true;
  bool _isSaving = false;

  List<TipoVehiculoModel> _tipos = [];
  TipoVehiculoModel? _selectedTipo;

  @override
  void initState() {
    super.initState();
    _setInitialValues();
    _loadTipos();
  }

  void _setInitialValues() {
    final v = widget.vehiculo;
    if (v == null) return;

    _marcaController.text = v.marca;
    _modeloController.text = v.modelo;
    _placaController.text = v.placa;
    _colorController.text = v.color ?? '';
    _anioController.text = v.anio?.toString() ?? '';
  }

  Future<void> _loadTipos() async {
    try {
      final tipos = await _vehiculoService.getTiposVehiculo();

      TipoVehiculoModel? selected;
      if (widget.vehiculo?.tipoVehiculoId != null) {
        for (final tipo in tipos) {
          if (tipo.id == widget.vehiculo!.tipoVehiculoId) {
            selected = tipo;
            break;
          }
        }
      }

      if (!mounted) return;

      setState(() {
        _tipos = tipos;
        _selectedTipo = selected;
        _isLoadingTipos = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoadingTipos = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar tipos: $e')),
      );
    }
  }

  @override
  void dispose() {
    _marcaController.dispose();
    _modeloController.dispose();
    _placaController.dispose();
    _colorController.dispose();
    _anioController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.black87, size: 20),
      filled: true,
      fillColor: const Color(0xFFF1F3F5),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: _decoration(label, icon),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;
    if (_selectedTipo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un tipo de vehículo')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (widget.isEdit) {
        final request = VehiculoUpdateRequestModel(
          tipoVehiculoId: _selectedTipo!.id,
          marca: _marcaController.text.trim(),
          modelo: _modeloController.text.trim(),
          placa: _placaController.text.trim().toUpperCase(),
          color: _colorController.text.trim().isEmpty
              ? null
              : _colorController.text.trim(),
          anio: _anioController.text.trim().isEmpty
              ? null
              : int.tryParse(_anioController.text.trim()),
        );

        final updated = await _vehiculoService.updateVehiculo(
          widget.vehiculo!.id,
          request,
        );

        if (!mounted) return;
        Navigator.pop(context, updated);
      } else {
        final request = VehiculoCreateRequestModel(
          tipoVehiculoId: _selectedTipo!.id,
          marca: _marcaController.text.trim(),
          modelo: _modeloController.text.trim(),
          placa: _placaController.text.trim().toUpperCase(),
          color: _colorController.text.trim().isEmpty
              ? null
              : _colorController.text.trim(),
          anio: _anioController.text.trim().isEmpty
              ? null
              : int.tryParse(_anioController.text.trim()),
        );

        final created = await _vehiculoService.createVehiculo(request);

        if (!mounted) return;
        Navigator.pop(context, created);
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEdit
                ? 'Error al actualizar vehículo: $e'
                : 'Error al crear vehículo: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isEdit ? 'Editar vehículo' : 'Nuevo vehículo';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          18,
          16,
          18,
          18 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 46,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),

                if (_isLoadingTipos)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: CircularProgressIndicator(color: Colors.black),
                  )
                else ...[
                  DropdownButtonFormField<TipoVehiculoModel>(
                    value: _selectedTipo,
                    items: _tipos.map((tipo) {
                      return DropdownMenuItem<TipoVehiculoModel>(
                        value: tipo,
                        child: Text(tipo.nombre),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedTipo = value);
                    },
                    decoration: _decoration(
                      'Tipo de vehículo',
                      Icons.category_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),

                  _buildField(
                    controller: _marcaController,
                    label: 'Marca',
                    icon: Icons.business_outlined,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 14),

                  _buildField(
                    controller: _modeloController,
                    label: 'Modelo',
                    icon: Icons.directions_car_outlined,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 14),

                  _buildField(
                    controller: _placaController,
                    label: 'Placa',
                    icon: Icons.pin_outlined,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _buildField(
                          controller: _colorController,
                          label: 'Color',
                          icon: Icons.palette_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildField(
                          controller: _anioController,
                          label: 'Año',
                          icon: Icons.calendar_today_outlined,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.3,
                              ),
                            )
                          : Text(widget.isEdit ? 'Guardar cambios' : 'Crear vehículo'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}