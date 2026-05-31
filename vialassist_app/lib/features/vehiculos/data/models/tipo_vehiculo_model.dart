class TipoVehiculoModel {
  final int id;
  final String nombre;
  final String? descripcion;
  final bool activo;

  TipoVehiculoModel({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.activo,
  });

  factory TipoVehiculoModel.fromJson(Map<String, dynamic> json) {
    return TipoVehiculoModel(
      id: json['id'],
      nombre: json['nombre'],
      descripcion: json['descripcion'],
      activo: json['activo'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'activo': activo,
    };
  }
}