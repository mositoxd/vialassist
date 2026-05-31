import 'dart:io';

class RegisterRequestModel {
  final String username;
  final String email;
  final String password;
  final String confirmPassword;
  final String nombres;
  final String apellidos;
  final String? celular;
  final String? ci;
  final String? direccion;
  final File? fotoPerfil;

  RegisterRequestModel({
    required this.username,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.nombres,
    required this.apellidos,
    this.celular,
    this.ci,
    this.direccion,
    this.fotoPerfil,
  });
}