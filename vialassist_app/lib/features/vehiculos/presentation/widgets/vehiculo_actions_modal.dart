import 'package:flutter/material.dart';

import '../../data/models/vehiculo_model.dart';

class VehiculoActionsModal extends StatelessWidget {
  final VehiculoModel vehiculo;
  final VoidCallback onEdit;
  final VoidCallback onInactivate;

  const VehiculoActionsModal({
    super.key,
    required this.vehiculo,
    required this.onEdit,
    required this.onInactivate,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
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
              '${vehiculo.marca} ${vehiculo.modelo}',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              vehiculo.placa,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F7),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _infoRow('Tipo', vehiculo.tipoVehiculo?.nombre ?? 'Sin tipo'),
                  _infoRow('Color', vehiculo.color ?? '-'),
                  _infoRow('Año', vehiculo.anio?.toString() ?? '-'),
                  _infoRow('Estado', vehiculo.activo ? 'Activo' : 'Inactivo'),
                ],
              ),
            ),
            const SizedBox(height: 14),

            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.black,
                child: Icon(Icons.edit_outlined, color: Colors.white),
              ),
              title: const Text('Editar vehículo'),
              onTap: onEdit,
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.red,
                child: Icon(Icons.block, color: Colors.white),
              ),
              title: const Text('Inactivar vehículo'),
              onTap: onInactivate,
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}