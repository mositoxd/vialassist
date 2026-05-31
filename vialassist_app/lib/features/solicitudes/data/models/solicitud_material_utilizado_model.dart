class SolicitudMaterialUtilizadoModel {
  final int id;
  final int servicioId;
  final String nombreMaterial;
  final String? descripcion;
  final int cantidad;
  final String? unidad;
  final double precioUnitario;
  final double subtotal;
  final String? fechaRegistro;

  SolicitudMaterialUtilizadoModel({
    required this.id,
    required this.servicioId,
    required this.nombreMaterial,
    this.descripcion,
    required this.cantidad,
    this.unidad,
    required this.precioUnitario,
    required this.subtotal,
    this.fechaRegistro,
  });

  factory SolicitudMaterialUtilizadoModel.fromJson(Map<String, dynamic> json) {
    return SolicitudMaterialUtilizadoModel(
      id: json['id'] ?? 0,
      servicioId: json['servicio_id'] ?? 0,
      nombreMaterial: json['nombre_material'] ?? '',
      descripcion: json['descripcion'],
      cantidad: json['cantidad'] ?? 0,
      unidad: json['unidad'],
      precioUnitario: (json['precio_unitario'] ?? 0).toDouble(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      fechaRegistro: json['fecha_registro'],
    );
  }
}