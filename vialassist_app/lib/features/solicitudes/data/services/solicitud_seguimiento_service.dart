import 'package:vialassist_app/core/constants/api_routes.dart';
import 'package:vialassist_app/features/solicitudes/data/models/solicitud_seguimiento_cliente_model.dart';
import 'package:vialassist_app/shared/services/api_service.dart';

class SolicitudSeguimientoService {
  final ApiService _apiService = ApiService();

  Future<SolicitudSeguimientoClienteModel> obtenerSeguimientoCliente(
    int solicitudId,
  ) async {
    final response = await _apiService.get(
      ApiRoutes.seguimientoClienteSolicitud(solicitudId),
      requiresAuth: true,
    );

    return SolicitudSeguimientoClienteModel.fromJson(response);
  }
}