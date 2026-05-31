

import 'package:vialassist_app/core/constants/api_routes.dart';
import 'package:vialassist_app/shared/services/api_service.dart';

import '../models/pago_resumen_model.dart';
import '../models/pago_transaccion_model.dart';

class PagosService {
  final ApiService _apiService = ApiService();

  Future<List<PagoTransaccionModel>> obtenerMisTransaccionesCliente({
    String? tipo,
    String? estado,
  }) async {
    String path = ApiRoutes.misTransaccionesCliente;

    final params = <String>[];

    if (tipo != null && tipo.isNotEmpty) {
      params.add('tipo=$tipo');
    }

    if (estado != null && estado.isNotEmpty) {
      params.add('estado=$estado');
    }

    if (params.isNotEmpty) {
      path = '$path?${params.join('&')}';
    }

    final response = await _apiService.get(
      path,
      requiresAuth: true,
    );

    return (response as List)
        .map((item) => PagoTransaccionModel.fromJson(item))
        .toList();
  }

  Future<PagoResumenModel> obtenerMiResumenCliente() async {
    final response = await _apiService.get(
      ApiRoutes.miResumenPagosCliente,
      requiresAuth: true,
    );

    return PagoResumenModel.fromJson(response);
  }

  Future<List<PagoTransaccionModel>> obtenerMisTransaccionesTaller({
    String? tipo,
    String? estado,
  }) async {
    String path = ApiRoutes.misTransaccionesTaller;

    final params = <String>[];

    if (tipo != null && tipo.isNotEmpty) {
      params.add('tipo=$tipo');
    }

    if (estado != null && estado.isNotEmpty) {
      params.add('estado=$estado');
    }

    if (params.isNotEmpty) {
      path = '$path?${params.join('&')}';
    }

    final response = await _apiService.get(
      path,
      requiresAuth: true,
    );

    return (response as List)
        .map((item) => PagoTransaccionModel.fromJson(item))
        .toList();
  }

  Future<PagoResumenModel> obtenerMiResumenTaller() async {
    final response = await _apiService.get(
      ApiRoutes.miResumenPagosTaller,
      requiresAuth: true,
    );

    return PagoResumenModel.fromJson(response);
  }
}