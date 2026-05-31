import 'tecnico_model.dart';

class TecnicoUsuarioResponseModel {
  final TecnicoModel tecnico;
  final Map<String, dynamic> usuario;

  TecnicoUsuarioResponseModel({
    required this.tecnico,
    required this.usuario,
  });

  factory TecnicoUsuarioResponseModel.fromJson(Map<String, dynamic> json) {
    return TecnicoUsuarioResponseModel(
      tecnico: TecnicoModel.fromJson(json['tecnico']),
      usuario: Map<String, dynamic>.from(json['usuario'] ?? {}),
    );
  }
}