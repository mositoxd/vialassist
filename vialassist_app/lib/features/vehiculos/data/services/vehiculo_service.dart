import '../../../../core/constants/api_routes.dart';
import '../../../../shared/services/api_service.dart';
import '../models/tipo_vehiculo_model.dart';
import '../models/vehiculo_create_request_model.dart';
import '../models/vehiculo_model.dart';
import '../models/vehiculo_update_request_model.dart';

class VehiculoService {
  final ApiService _apiService = ApiService();

  List<dynamic> _extractList(dynamic response) {
    if (response is List) {
      return response;
    }

    if (response is Map<String, dynamic>) {
      final possibleList = response['results'] ??
          response['data'] ??
          response['items'] ??
          response['vehiculos'] ??
          response['tipos'];

      if (possibleList is List) {
        return possibleList;
      }

      final message = response['detail'] ??
          response['message'] ??
          'La respuesta no contiene una lista válida.';

      throw Exception(message.toString());
    }

    throw Exception(
      'La API no devolvió una lista válida. Respuesta: ${response.toString()}',
    );
  }

  Future<List<TipoVehiculoModel>> getTiposVehiculo() async {
    final response = await _apiService.get(
      ApiRoutes.tiposVehiculo,
      requiresAuth: true, // tu backend pide token
    );

    final list = _extractList(response);

    return list
        .map((e) => TipoVehiculoModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<VehiculoModel>> getMisVehiculos() async {
    final response = await _apiService.get(
      ApiRoutes.misVehiculos,
      requiresAuth: true,
    );

    final list = _extractList(response);

    return list
        .map((e) => VehiculoModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<VehiculoModel> createVehiculo(
    VehiculoCreateRequestModel request,
  ) async {
    final response = await _apiService.post(
      ApiRoutes.vehiculos,
      body: request.toJson(),
      requiresAuth: true,
    );

    if (response is! Map<String, dynamic>) {
      throw Exception('La API no devolvió un vehículo válido.');
    }

    return VehiculoModel.fromJson(response);
  }

  Future<VehiculoModel> getVehiculoById(int id) async {
    final response = await _apiService.get(
      ApiRoutes.vehiculoPorId(id),
      requiresAuth: true,
    );

    if (response is! Map<String, dynamic>) {
      throw Exception('La API no devolvió un vehículo válido.');
    }

    return VehiculoModel.fromJson(response);
  }

  Future<VehiculoModel> updateVehiculo(
    int id,
    VehiculoUpdateRequestModel request,
  ) async {
    final response = await _apiService.put(
      ApiRoutes.vehiculoPorId(id),
      body: request.toJson(),
      requiresAuth: true,
    );

    if (response is! Map<String, dynamic>) {
      throw Exception('La API no devolvió un vehículo válido.');
    }

    return VehiculoModel.fromJson(response);
  }

  Future<VehiculoModel> inactivarVehiculo(int id) async {
    final response = await _apiService.patch(
      ApiRoutes.inactivarVehiculo(id),
      requiresAuth: true,
    );

    if (response is! Map<String, dynamic>) {
      throw Exception('La API no devolvió un vehículo válido.');
    }

    return VehiculoModel.fromJson(response);
  }
}