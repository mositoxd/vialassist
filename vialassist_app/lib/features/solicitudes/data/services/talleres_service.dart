
import 'package:vialassist_app/core/constants/api_routes.dart';
import 'package:vialassist_app/shared/services/api_service.dart';

import '../models/taller_activo_model.dart';

class TalleresService {
  final ApiService _apiService = ApiService();

  Future<List<TallerActivoModel>> listarTalleresActivos() async {
    final response = await _apiService.get(
      ApiRoutes.talleresActivos,
      requiresAuth: true,
    );

    if (response is List) {
      return response
          .map((item) => TallerActivoModel.fromJson(item))
          .toList();
    }

    return [];
  }
}