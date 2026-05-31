import 'package:vialassist_app/features/auth/data/models/rol_response_model.dart';

class UsuarioRolModel {
  final int id;
  final DateTime? fechaAsignacion;
  final RolModel rol;

  UsuarioRolModel({
    required this.id,
    this.fechaAsignacion,
    required this.rol,
  });

  factory UsuarioRolModel.fromJson(Map<String, dynamic> json) {
    return UsuarioRolModel(
      id: json['id'],
      fechaAsignacion: json['fecha_asignacion'] != null
          ? DateTime.tryParse(json['fecha_asignacion'])
          : null,
      rol: RolModel.fromJson(json['rol']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fecha_asignacion': fechaAsignacion?.toIso8601String(),
      'rol': rol.toJson(),
    };
  }
}