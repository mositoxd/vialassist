import 'notificacion_model.dart';

class NotificacionesListResponseModel {
  final int total;
  final int noLeidas;
  final List<NotificacionModel> items;

  NotificacionesListResponseModel({
    required this.total,
    required this.noLeidas,
    required this.items,
  });

  factory NotificacionesListResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawItems = json['items'];

    return NotificacionesListResponseModel(
      total: json['total'] ?? 0,
      noLeidas: json['no_leidas'] ?? 0,
      items: rawItems is List
          ? rawItems
              .map((item) => NotificacionModel.fromJson(item))
              .toList()
          : [],
    );
  }
}