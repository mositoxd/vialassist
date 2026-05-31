import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_routes.dart';
import '../../../../shared/services/api_service.dart';
import '../models/tecnico_model.dart';
import '../models/tecnico_requests.dart';
import '../models/tecnico_usuario_response_model.dart';

class TecnicoService {
  final ApiService _apiService = ApiService();

  void _logResponse(String titulo, dynamic response) {
    debugPrint('========== $titulo ==========');
    debugPrint('TIPO: ${response.runtimeType}');
    debugPrint('DATA: $response');
    debugPrint('====================================');
  }

  TecnicoModel _parseTecnico(dynamic response, String origen) {
    try {
      if (response is! Map<String, dynamic>) {
        throw Exception(
          'Respuesta inválida en $origen. Se esperaba Map<String, dynamic> y llegó ${response.runtimeType}',
        );
      }

      return TecnicoModel.fromJson(response);
    } catch (e, stack) {
      debugPrint('========== ERROR PARSE TECNICO ==========');
      debugPrint('ORIGEN: $origen');
      debugPrint('ERROR: $e');
      debugPrint('STACK: $stack');
      debugPrint('JSON: $response');
      debugPrint('=========================================');
      rethrow;
    }
  }

  List<TecnicoModel> _parseListaTecnicos(dynamic response, String origen) {
    try {
      if (response is! List) {
        throw Exception(
          'Respuesta inválida en $origen. Se esperaba List y llegó ${response.runtimeType}',
        );
      }

      return response
          .map((item) => _parseTecnico(item, origen))
          .toList();
    } catch (e, stack) {
      debugPrint('========== ERROR LISTA TECNICOS ==========');
      debugPrint('ORIGEN: $origen');
      debugPrint('ERROR: $e');
      debugPrint('STACK: $stack');
      debugPrint('JSON: $response');
      debugPrint('==========================================');
      rethrow;
    }
  }

  Future<List<TecnicoModel>> listarTecnicos() async {
    final response = await _apiService.get(
      ApiRoutes.tecnicos,
      requiresAuth: true,
    );

    _logResponse('LISTAR TECNICOS', response);

    return _parseListaTecnicos(response, 'listarTecnicos');
  }

  Future<List<TecnicoModel>> listarTecnicosDeMiTaller() async {
    final response = await _apiService.get(
      ApiRoutes.tecnicosDeMiTaller,
      requiresAuth: true,
    );

    _logResponse('TECNICOS DE MI TALLER', response);

    return _parseListaTecnicos(response, 'listarTecnicosDeMiTaller');
  }

  Future<List<TecnicoModel>> listarTecnicosPorTaller(int tallerId) async {
    final response = await _apiService.get(
      ApiRoutes.tecnicosPorTaller(tallerId),
      requiresAuth: true,
    );

    _logResponse('TECNICOS POR TALLER $tallerId', response);

    return _parseListaTecnicos(response, 'listarTecnicosPorTaller');
  }

  Future<TecnicoModel> obtenerMiPerfilTecnico() async {
    final response = await _apiService.get(
      ApiRoutes.miPerfilTecnico,
      requiresAuth: true,
    );

    _logResponse('MI PERFIL TECNICO', response);

    return _parseTecnico(response, 'obtenerMiPerfilTecnico');
  }

  Future<TecnicoModel> obtenerTecnicoPorId(int tecnicoId) async {
    final response = await _apiService.get(
      ApiRoutes.tecnicoPorId(tecnicoId),
      requiresAuth: true,
    );

    _logResponse('TECNICO POR ID $tecnicoId', response);

    return _parseTecnico(response, 'obtenerTecnicoPorId');
  }

  Future<TecnicoUsuarioResponseModel> obtenerUsuarioDeTecnico(
    int tecnicoId,
  ) async {
    final response = await _apiService.get(
      ApiRoutes.usuarioDeTecnico(tecnicoId),
      requiresAuth: true,
    );

    _logResponse('USUARIO DE TECNICO $tecnicoId', response);

    if (response is! Map<String, dynamic>) {
      throw Exception(
        'Respuesta inválida en obtenerUsuarioDeTecnico. Llegó ${response.runtimeType}',
      );
    }

    return TecnicoUsuarioResponseModel.fromJson(response);
  }

  Future<TecnicoModel> actualizarTecnico(
    int tecnicoId,
    TecnicoUpdateRequestModel payload,
  ) async {
    final response = await _apiService.patch(
      ApiRoutes.actualizarTecnico(tecnicoId),
      body: payload.toJson(),
      requiresAuth: true,
    );

    _logResponse('ACTUALIZAR TECNICO $tecnicoId', response);

    return _parseTecnico(response, 'actualizarTecnico');
  }

  Future<TecnicoModel> actualizarDisponibilidadTecnico(
    int tecnicoId,
    bool disponible,
  ) async {
    final payload = TecnicoDisponibilidadUpdateRequestModel(
      disponible: disponible,
    );

    final response = await _apiService.patch(
      ApiRoutes.actualizarDisponibilidadTecnico(tecnicoId),
      body: payload.toJson(),
      requiresAuth: true,
    );

    _logResponse('ACTUALIZAR DISPONIBILIDAD TECNICO $tecnicoId', response);

    return _parseTecnico(response, 'actualizarDisponibilidadTecnico');
  }

  Future<TecnicoModel> actualizarMiUbicacion(
    TecnicoUbicacionUpdateRequestModel payload,
  ) async {
    final response = await _apiService.patch(
      ApiRoutes.actualizarMiUbicacionTecnico,
      body: payload.toJson(),
      requiresAuth: true,
    );

    _logResponse('ACTUALIZAR MI UBICACION TECNICO', response);

    return _parseTecnico(response, 'actualizarMiUbicacion');
  }
}