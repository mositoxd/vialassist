import '../../../../core/constants/api_routes.dart';
import '../../../../shared/services/api_service.dart';
import '../../../solicitudes/data/models/solicitud_model.dart';
import '../models/actualizar_asignacion_tecnico_request_model.dart';

class TecnicoAsignacionesService {
  final ApiService _apiService = ApiService();

  Future<List<SolicitudModel>> getMisAsignaciones() async {
    final response = await _apiService.get(
      ApiRoutes.misAsignacionesTecnico,
      requiresAuth: true,
    );

    final List<dynamic> data = response as List<dynamic>;
    return data
        .map((item) => SolicitudModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<SolicitudModel> getAsignacionBySolicitudId(int solicitudId) async {
    final response = await _apiService.get(
      ApiRoutes.asignacionTecnicoPorSolicitud(solicitudId),
      requiresAuth: true,
    );

    return SolicitudModel.fromJson(response as Map<String, dynamic>);
  }

  Future<SolicitudModel> actualizarEstadoAsignacionTecnico(
    int solicitudId,
    ActualizarAsignacionTecnicoRequestModel request,
  ) async {
    final response = await _apiService.patch(
      ApiRoutes.actualizarEstadoAsignacionTecnico(solicitudId),
      body: request.toJson(),
      requiresAuth: true,
    );

    return SolicitudModel.fromJson(response as Map<String, dynamic>);
  }
}