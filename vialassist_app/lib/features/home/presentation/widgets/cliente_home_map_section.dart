import 'package:flutter/material.dart';
import 'package:vialassist_app/features/solicitudes/data/models/solicitud_model.dart';

import 'cliente_solicitud_mapa_widget.dart';

class ClienteHomeMapSection extends StatelessWidget {
  final SolicitudModel? solicitud;
  final bool bloqueado;

  const ClienteHomeMapSection({
    super.key,
    required this.solicitud,
    required this.bloqueado,
    VoidCallback? onSeleccionarSolicitud,
  });

  @override
  Widget build(BuildContext context) {
    final mapHeight = MediaQuery.of(context).size.height * 0.46;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: mapHeight,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClienteSolicitudMapaWidget(
                key: ValueKey(
                  solicitud == null
                      ? 'map_empty'
                      : 'map_solicitud_${solicitud!.id}',
                ),
                solicitud: solicitud,
              ),
            ),

            if (bloqueado)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.50),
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
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.map_outlined,
                              size: 42,
                              color: Colors.black,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Aquí se mostrará el mapa',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              solicitud == null
                                  ? 'No tienes una solicitud activa para mostrar en el mapa.'
                                  : 'La solicitud actual ya no tiene seguimiento activo.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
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
              ),
          ],
        ),
      ),
    );
  }
}