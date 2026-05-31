class RolModel {
  final int id;
  final String nombre;
  final String? descripcion;
  final bool activo;

  RolModel({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.activo,
  });

  factory RolModel.fromJson(Map<String, dynamic> json) {
    return RolModel(
      id: json['id'],
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'],
      activo: json['activo'] ?? false,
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