import 'usuario_response_model.dart';

class TokenResponseModel {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final UsuarioResponseModel usuario;

  TokenResponseModel({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.usuario,
  });

  factory TokenResponseModel.fromJson(Map<String, dynamic> json) {
    return TokenResponseModel(
      accessToken: json['access_token'],
      refreshToken: json['refresh_token'],
      tokenType: json['token_type'] ?? 'bearer',
      usuario: UsuarioResponseModel.fromJson(json['usuario']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'token_type': tokenType,
      'usuario': usuario.toJson(),
    };
  }
}