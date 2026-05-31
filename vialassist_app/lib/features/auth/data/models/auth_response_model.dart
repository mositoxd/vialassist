class AuthResponseModel {
  final String message;
  final Map<String, dynamic>? usuario;

  AuthResponseModel({
    required this.message,
    this.usuario,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      message: json['message'] ?? '',
      usuario: json['usuario'],
    );
  }
}