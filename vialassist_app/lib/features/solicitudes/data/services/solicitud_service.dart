import 'dart:io';

import '../../../../core/constants/api_routes.dart';
import '../../../../shared/services/api_service.dart';
import '../models/metodo_pago_model.dart';
import '../models/registrar_pago_request_model.dart';
import '../models/solicitud_create_request_model.dart';
import '../models/solicitud_cobro_model.dart';
import '../models/solicitud_model.dart';
import '../models/solicitud_update_estado_request_model.dart';

class SolicitudService {
  final ApiService _apiService = ApiService();

  Future<SolicitudModel> createSolicitud(
    SolicitudCreateRequestModel request,
  ) async {
    final Map<String, List<File>> files = {
      'imagenes': request.imagenes.map((e) => e.file).toList(),
      'audios': request.audios.map((e) => e.file).toList(),
    };

    final response = await _apiService.multipartPostMultiple(
      ApiRoutes.solicitudes,
      fields: request.toFields(),
      files: files,
      requiresAuth: true,
    );

    return SolicitudModel.fromJson(response);
  }

  Future<List<SolicitudModel>> getMisSolicitudes() async {
    final response = await _apiService.get(
      ApiRoutes.misSolicitudes,
      requiresAuth: true,
    );

    return (response as List)
        .map((e) => SolicitudModel.fromJson(e))
        .toList();
  }

  Future<SolicitudModel> getSolicitudById(int id) async {
    final response = await _apiService.get(
      ApiRoutes.solicitudPorId(id),
      requiresAuth: true,
    );

    return SolicitudModel.fromJson(response);
  }

  Future<SolicitudModel> updateEstadoSolicitud(
    int id,
    SolicitudUpdateEstadoRequestModel request,
  ) async {
    final response = await _apiService.patch(
      ApiRoutes.actualizarEstadoSolicitud(id),
      body: request.toJson(),
      requiresAuth: true,
    );

    return SolicitudModel.fromJson(response);
  }

  Future<List<MetodoPagoModel>> getMetodosPagoDisponibles() async {
    final response = await _apiService.get(
      ApiRoutes.metodosPagoDisponibles,
      requiresAuth: true,
    );

    return (response as List)
        .map((e) => MetodoPagoModel.fromJson(e))
        .toList();
  }

  Future<SolicitudCobroModel> registrarPagoSolicitud(
    int solicitudId,
    RegistrarPagoRequestModel request,
  ) async {
    final response = await _apiService.multipartPost(
      ApiRoutes.registrarPagoSolicitud(solicitudId),
      fields: request.toFields(),
      file: request.comprobante,
      fileField: 'comprobante',
      requiresAuth: true,
    );

    return SolicitudCobroModel.fromJson(response);
  }
}