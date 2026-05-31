import '../../../../core/constants/api_routes.dart';
import '../../../../shared/services/api_service.dart';
import '../models/auth_response_model.dart';
import '../models/check_availability_request.dart';
import '../models/check_availability_response.dart';
import '../models/login_request_model.dart';
import '../models/message_response_model.dart';
import '../models/refresh_token_request_model.dart';
import '../models/register_request_model.dart';
import '../models/token_response_model.dart';
import '../models/usuario_response_model.dart';
import '../models/verify_email_request.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<CheckAvailabilityResponse> checkAvailability(
    CheckAvailabilityRequest request,
  ) async {
    final response = await _apiService.post(
      ApiRoutes.checkAvailability,
      body: request.toJson(),
    );

    return CheckAvailabilityResponse.fromJson(response);
  }

  Future<AuthResponseModel> register(RegisterRequestModel request) async {
    final response = await _apiService.multipartPost(
      ApiRoutes.register,
      fields: {
        'username': request.username,
        'email': request.email,
        'password': request.password,
        'confirm_password': request.confirmPassword,
        'nombres': request.nombres,
        'apellidos': request.apellidos,
        'celular': request.celular ?? '',
        'ci': request.ci ?? '',
        'direccion': request.direccion ?? '',
      },
      file: request.fotoPerfil,
      fileField: 'foto_perfil',
    );

    return AuthResponseModel.fromJson(response);
  }

  Future<void> verifyEmail(VerifyEmailRequest request) async {
    await _apiService.post(
      ApiRoutes.verifyEmail,
      body: request.toJson(),
    );
  }

  Future<void> resendCode(String email) async {
    await _apiService.post(
      ApiRoutes.resendCode,
      body: {'email': email},
    );
  }

  Future<TokenResponseModel> login(LoginRequestModel request) async {
    final response = await _apiService.post(
      ApiRoutes.login,
      body: request.toJson(),
    );

    return TokenResponseModel.fromJson(response);
  }

  Future<TokenResponseModel> refreshToken(String refreshToken) async {
    final response = await _apiService.post(
      ApiRoutes.refresh,
      body: RefreshTokenRequestModel(
        refreshToken: refreshToken,
      ).toJson(),
    );

    return TokenResponseModel.fromJson(response);
  }

  Future<UsuarioResponseModel> getMe() async {
    final response = await _apiService.get(
      ApiRoutes.me,
      requiresAuth: true,
    );

    return UsuarioResponseModel.fromJson(response);
  }

  Future<MessageResponseModel> logout() async {
    final response = await _apiService.post(
      ApiRoutes.logout,
      requiresAuth: true,
    );

    return MessageResponseModel.fromJson(response);
  }
}