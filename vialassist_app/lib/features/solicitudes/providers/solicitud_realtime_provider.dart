import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class SolicitudRealtimeProvider extends ChangeNotifier {
  WebSocketChannel? _channel;

  int? solicitudId;
  bool conectado = false;
  bool conectando = false;

  String? estadoSolicitud;
  String? estadoTecnico;
  String? ultimoMensaje;

  double? tecnicoLatitud;
  double? tecnicoLongitud;

  void conectar({
    required int solicitudId,
  }) {
    if (this.solicitudId == solicitudId && conectado) return;

    desconectar();

    this.solicitudId = solicitudId;
    conectando = true;
    conectado = false;
    ultimoMensaje = 'Conectando al seguimiento...';
    notifyListeners();

    final uri = Uri.parse(
      'ws://10.0.2.2:8000/ws/solicitudes/$solicitudId',
    );

    print('🔌 WS URI REAL: $uri');

    try {
      _channel = WebSocketChannel.connect(uri);

      _channel!.stream.listen(
        (message) {
          try {
            final decoded = jsonDecode(message);

            if (decoded is Map<String, dynamic>) {
              _procesarEvento(decoded);
            } else {
              ultimoMensaje = 'Mensaje WebSocket inválido';
              notifyListeners();
            }
          } catch (e) {
            ultimoMensaje = 'Error procesando mensaje WebSocket';
            print('❌ Error decodificando WS: $e');
            notifyListeners();
          }
        },
        onError: (error) {
          conectado = false;
          conectando = false;
          ultimoMensaje = 'Error de conexión WebSocket';

          print('❌ Error WS: $error');

          notifyListeners();
        },
        onDone: () {
          conectado = false;
          conectando = false;
          ultimoMensaje = 'Conexión WebSocket cerrada';

          print('🔌 WS cerrado');

          notifyListeners();
        },
        cancelOnError: false,
      );
    } catch (e) {
      conectado = false;
      conectando = false;
      ultimoMensaje = 'No se pudo conectar al WebSocket';

      print('❌ No se pudo abrir WS: $e');

      notifyListeners();
    }
  }

  void _procesarEvento(Map<String, dynamic> data) {
    final type = data['type'];

    print('📩 WS EVENTO RECIBIDO: $data');

    if (type == 'connection_success') {
      conectado = true;
      conectando = false;
      ultimoMensaje = data['message'] ?? 'Conectado al seguimiento';
    }

    else if (type == 'solicitud_aceptada') {
      estadoSolicitud = data['estado'] ?? estadoSolicitud;
      ultimoMensaje = data['message'] ?? 'Solicitud aceptada';
    }

    else if (type == 'solicitud_rechazada') {
      estadoSolicitud = data['estado'] ?? estadoSolicitud;
      ultimoMensaje = data['message'] ?? 'Solicitud rechazada';
    }

    else if (type == 'tecnico_asignado') {
      estadoTecnico = 'asignado';
      ultimoMensaje = data['message'] ?? 'Técnico asignado';
    }

    else if (type == 'estado_solicitud_actualizado') {
      estadoSolicitud = data['estado_nuevo'] ?? estadoSolicitud;
      ultimoMensaje = data['message'] ?? 'Estado de solicitud actualizado';
    }

    else if (type == 'estado_tecnico_actualizado') {
      estadoTecnico = data['estado_nuevo'] ?? estadoTecnico;
      estadoSolicitud = data['estado_solicitud'] ?? estadoSolicitud;
      ultimoMensaje = data['message'] ?? 'Estado técnico actualizado';
    }

    else if (type == 'ubicacion_tecnico_actualizada') {
      tecnicoLatitud = (data['tecnico_latitud'] as num?)?.toDouble();
      tecnicoLongitud = (data['tecnico_longitud'] as num?)?.toDouble();
      ultimoMensaje = data['message'] ?? 'Ubicación actualizada';
    }

    else if (type == 'solicitud_finalizada') {
      estadoSolicitud = 'finalizado';
      estadoTecnico = 'finalizado';
      ultimoMensaje = data['message'] ?? 'Servicio finalizado';
    }

    else if (type == 'echo') {
      ultimoMensaje = data['message'] ?? 'Mensaje recibido';
    }

    else {
      ultimoMensaje = 'Evento WebSocket no reconocido: $type';
    }

    notifyListeners();
  }

  void enviarMensajePrueba(String mensaje) {
    _channel?.sink.add(mensaje);
  }

  void desconectar() {
    _channel?.sink.close();
    _channel = null;

    conectado = false;
    conectando = false;
  }

  void limpiarDatos() {
    solicitudId = null;
    estadoSolicitud = null;
    estadoTecnico = null;
    ultimoMensaje = null;
    tecnicoLatitud = null;
    tecnicoLongitud = null;
    conectado = false;
    conectando = false;

    notifyListeners();
  }

  @override
  void dispose() {
    desconectar();
    super.dispose();
  }
}