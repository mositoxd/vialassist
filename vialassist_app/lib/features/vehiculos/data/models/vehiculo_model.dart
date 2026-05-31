import 'tipo_vehiculo_model.dart';

class VehiculoModel {
  final int id;
  final int usuarioId;
  final int? tipoVehiculoId;
  final String marca;
  final String modelo;
  final String placa;
  final String? color;
  final int? anio;
  final bool activo;
  final TipoVehiculoModel? tipoVehiculo;

  VehiculoModel({
    required this.id,
    required this.usuarioId,
    this.tipoVehiculoId,
    required this.marca,
    required this.modelo,
    required this.placa,
    this.color,
    this.anio,
    required this.activo,
    this.tipoVehiculo,
  });

  factory VehiculoModel.fromJson(Map<String, dynamic> json) {
  final tipoJson = json['tipo_vehiculo'];

  return VehiculoModel(
    id: json['id'],
    usuarioId: json['usuario_id'],

    // 🔥 FIX AQUÍ
    tipoVehiculoId: json['tipo_vehiculo_id'] ?? tipoJson?['id'],

    marca: json['marca'],
    modelo: json['modelo'],
    placa: json['placa'],
    color: json['color'],
    anio: json['anio'],
    activo: json['activo'] ?? true,

    tipoVehiculo: tipoJson != null
        ? TipoVehiculoModel.fromJson(tipoJson)
        : null,
  );
}

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuario_id': usuarioId,
      'tipo_vehiculo_id': tipoVehiculoId,
      'marca': marca,
      'modelo': modelo,
      'placa': placa,
      'color': color,
      'anio': anio,
      'activo': activo,
      'tipo_vehiculo': tipoVehiculo?.toJson(),
    };
  }
}