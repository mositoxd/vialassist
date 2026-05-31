class MetodoPagoModel {
  final int id;
  final String nombre;
  final String codigo;
  final String? descripcion;
  final String? proveedor;
  final bool requierePasarela;
  final bool activo;

  MetodoPagoModel({
    required this.id,
    required this.nombre,
    required this.codigo,
    this.descripcion,
    this.proveedor,
    required this.requierePasarela,
    required this.activo,
  });

  factory MetodoPagoModel.fromJson(Map<String, dynamic> json) {
    return MetodoPagoModel(
      id: json['id'],
      nombre: json['nombre'],
      codigo: json['codigo'],
      descripcion: json['descripcion'],
      proveedor: json['proveedor'],
      requierePasarela: json['requiere_pasarela'] ?? false,
      activo: json['activo'] ?? true,
    );
  }
}