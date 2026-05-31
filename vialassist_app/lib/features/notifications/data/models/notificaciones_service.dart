import 'package:vialassist_app/core/constants/api_routes.dart';
import 'package:vialassist_app/shared/services/api_service.dart';

import '../models/notificacion_model.dart';
import '../models/notificaciones_list_response_model.dart';

class NotificacionesService {
  final ApiService _apiService = ApiService();

  Future<NotificacionesListResponseModel> obtenerMisNotificaciones({
    bool soloNoLeidas = false,
    int page = 1,
    int size = 20,
  }) async {
    final endpoint = Uri(
      path: ApiRoutes.misNotificaciones,
      queryParameters: {
        'solo_no_leidas': soloNoLeidas.toString(),
        'page': page.toString(),
        'size': size.toString(),
      },
    ).toString();

    final response = await _apiService.get(
      endpoint,
      requiresAuth: true,
    );

    return NotificacionesListResponseModel.fromJson(response);
  }

  Future<NotificacionesListResponseModel> obtenerPorUsuario({
    required int usuarioId,
    bool soloNoLeidas = false,
    int page = 1,
    int size = 20,
  }) async {
    final endpoint = Uri(
      path: ApiRoutes.notificacionesPorUsuario(usuarioId),
      queryParameters: {
        'solo_no_leidas': soloNoLeidas.toString(),
        'page': page.toString(),
        'size': size.toString(),
      },
    ).toString();

    final response = await _apiService.get(
      endpoint,
      requiresAuth: true,
    );

    return NotificacionesListResponseModel.fromJson(response);
  }

  Future<NotificacionModel> marcarComoLeida(int notificacionId) async {
    final response = await _apiService.patch(
      ApiRoutes.marcarNotificacionLeida(notificacionId),
      requiresAuth: true,
    );

    return NotificacionModel.fromJson(response);
  }
}