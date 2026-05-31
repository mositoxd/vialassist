class VehiculoUpdateRequestModel {
  final int? tipoVehiculoId;
  final String? marca;
  final String? modelo;
  final String? placa;
  final String? color;
  final int? anio;
  final bool? activo;

  VehiculoUpdateRequestModel({
    this.tipoVehiculoId,
    this.marca,
    this.modelo,
    this.placa,
    this.color,
    this.anio,
    this.activo,
  });

  Map<String, dynamic> toJson() {
    return {
      'tipo_vehiculo_id': tipoVehiculoId,
      'marca': marca,
      'modelo': modelo,
      'placa': placa,
      'color': color,
      'anio': anio,
      'activo': activo,
    }..removeWhere((key, value) => value == null);
  }
}