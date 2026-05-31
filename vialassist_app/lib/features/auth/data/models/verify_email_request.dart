class VerifyEmailRequest {
  final String email;
  final String codigo;

  VerifyEmailRequest({
    required this.email,
    required this.codigo,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'codigo': codigo,
    };
  }
}