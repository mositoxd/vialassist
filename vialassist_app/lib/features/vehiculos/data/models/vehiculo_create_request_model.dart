class VehiculoCreateRequestModel {
  final int tipoVehiculoId;
  final String marca;
  final String modelo;
  final String placa;
  final String? color;
  final int? anio;

  VehiculoCreateRequestModel({
    required this.tipoVehiculoId,
    required this.marca,
    required this.modelo,
    required this.placa,
    this.color,
    this.anio,
  });

  Map<String, dynamic> toJson() {
    return {
      'tipo_vehiculo_id': tipoVehiculoId,
      'marca': marca,
      'modelo': modelo,
      'placa': placa,
      'color': color,
      'anio': anio,
    };
  }
}