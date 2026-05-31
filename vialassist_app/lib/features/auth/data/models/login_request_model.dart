class LoginRequestModel {
  final String identifier;
  final String password;
  final String? pushToken;
  final String plataforma;
  final String proveedor;
  final String? userAgent;

  LoginRequestModel({
    required this.identifier,
    required this.password,
    this.pushToken,
    this.plataforma = 'mobile',
    this.proveedor = 'fcm',
    this.userAgent,
  });

  Map<String, dynamic> toJson() {
    return {
      'identifier': identifier,
      'password': password,
      'push_token': pushToken,
      'plataforma': plataforma,
      'proveedor': proveedor,
      'user_agent': userAgent,
    };
  }
}