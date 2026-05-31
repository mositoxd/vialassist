class PagoResumenModel {
  final int cantidadTransacciones;
  final double totalPagado;
  final double totalComisionPlataforma;
  final double totalTaller;
  final String moneda;

  PagoResumenModel({
    required this.cantidadTransacciones,
    required this.totalPagado,
    required this.totalComisionPlataforma,
    required this.totalTaller,
    required this.moneda,
  });

  factory PagoResumenModel.fromJson(Map<String, dynamic> json) {
    return PagoResumenModel(
      cantidadTransacciones: json['cantidad_transacciones'] ?? 0,
      totalPagado: (json['total_pagado'] ?? 0).toDouble(),
      totalComisionPlataforma:
          (json['total_comision_plataforma'] ?? 0).toDouble(),
      totalTaller: (json['total_taller'] ?? 0).toDouble(),
      moneda: json['moneda'] ?? 'BOB',
    );
  }
}