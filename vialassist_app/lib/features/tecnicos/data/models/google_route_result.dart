class GoogleRouteResult {
  final String encodedPolyline;
  final int distanceMeters;
  final int durationSeconds;

  const GoogleRouteResult({
    required this.encodedPolyline,
    required this.distanceMeters,
    required this.durationSeconds,
  });

  double get distanceKm => distanceMeters / 1000;

  int get durationMinutes => (durationSeconds / 60).ceil();

  factory GoogleRouteResult.fromJson(Map<String, dynamic> json) {
    final routes = json['routes'] as List<dynamic>?;

    if (routes == null || routes.isEmpty) {
      throw Exception('Google Routes no devolvió rutas');
    }

    final route = routes.first as Map<String, dynamic>;

    // 🔥 AQUÍ ESTÁ EL FIX CLAVE
    final polylineMap = route['polyline'] as Map<String, dynamic>?;

    final encodedPolyline = polylineMap?['encodedPolyline'] as String?;

    if (encodedPolyline == null || encodedPolyline.isEmpty) {
      throw Exception('La ruta no tiene encodedPolyline');
    }

    final durationText = route['duration']?.toString() ?? '0s';

    final durationSeconds = int.tryParse(
          durationText.replaceAll('s', ''),
        ) ??
        0;

    return GoogleRouteResult(
      encodedPolyline: encodedPolyline,
      distanceMeters: route['distanceMeters'] ?? 0,
      durationSeconds: durationSeconds,
    );
  }
}