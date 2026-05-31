import 'package:vialassist_app/features/auth/data/models/usuario_rol_model.dart';

class UsuarioResponseModel {
  final int id;
  final String username;
  final String email;
  final String? nombres;
  final String? apellidos;
  final String? celular;
  final String? ci;
  final String? direccion;
  final String? fotoPerfil;
  final bool activo;
  final bool emailVerificado;
  final DateTime? fechaRegistro;
  final List<UsuarioRolModel> roles;

  UsuarioResponseModel({
    required this.id,
    required this.username,
    required this.email,
    this.nombres,
    this.apellidos,
    this.celular,
    this.ci,
    this.direccion,
    this.fotoPerfil,
    required this.activo,
    required this.emailVerificado,
    this.fechaRegistro,
    required this.roles,
  });

  factory UsuarioResponseModel.fromJson(Map<String, dynamic> json) {
    return UsuarioResponseModel(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      nombres: json['nombres'],
      apellidos: json['apellidos'],
      celular: json['celular'],
      ci: json['ci'],
      direccion: json['direccion'],
      fotoPerfil: json['foto_perfil'],
      activo: json['activo'] ?? false,
      emailVerificado: json['email_verificado'] ?? false,
      fechaRegistro: json['fecha_registro'] != null
          ? DateTime.tryParse(json['fecha_registro'])
          : null,
      roles: (json['roles'] as List<dynamic>? ?? [])
          .map((e) => UsuarioRolModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'nombres': nombres,
      'apellidos': apellidos,
      'celular': celular,
      'ci': ci,
      'direccion': direccion,
      'foto_perfil': fotoPerfil,
      'activo': activo,
      'email_verificado': emailVerificado,
      'fecha_registro': fechaRegistro?.toIso8601String(),
      'roles': roles.map((e) => e.toJson()).toList(), // 🔥 IMPORTANTE
    };
  }

  // 🔥 helper pro
  bool hasRole(String roleName) {
    return roles.any(
      (item) => item.rol.nombre.toLowerCase() == roleName.toLowerCase(),
    );
  }
}