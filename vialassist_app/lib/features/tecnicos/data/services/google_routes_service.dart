import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/google_route_result.dart';

class GoogleRoutesService {
  static const String _baseUrl =
      'https://routes.googleapis.com/directions/v2:computeRoutes';

  final String? _apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];

  Future<GoogleRouteResult> obtenerRuta({
  required double originLat,
  required double originLng,
  required double destLat,
  required double destLng,
}) async {
  if (_apiKey == null || _apiKey!.isEmpty) {
    throw Exception('No se encontró GOOGLE_MAPS_API_KEY en el .env');
  }

  print('================ GOOGLE ROUTES REQUEST ================');
  print('ORIGIN: $originLat, $originLng');
  print('DEST: $destLat, $destLng');
  print('API KEY EXISTS: ${_apiKey != null && _apiKey!.isNotEmpty}');
  print('=======================================================');

  final response = await http.post(
    Uri.parse(_baseUrl),
    headers: {
      'Content-Type': 'application/json',
      'X-Goog-Api-Key': _apiKey!,
      'X-Goog-FieldMask':
          'routes.distanceMeters,routes.duration,routes.polyline.encodedPolyline',
    },
    body: jsonEncode({
      'origin': {
        'location': {
          'latLng': {
            'latitude': originLat,
            'longitude': originLng,
          }
        }
      },
      'destination': {
        'location': {
          'latLng': {
            'latitude': destLat,
            'longitude': destLng,
          }
        }
      },
      'travelMode': 'DRIVE',
      'routingPreference': 'TRAFFIC_AWARE',
      'polylineQuality': 'HIGH_QUALITY',
      'polylineEncoding': 'ENCODED_POLYLINE',
    }),
  );

  print('================ GOOGLE ROUTES RESPONSE ===============');
  print('STATUS CODE: ${response.statusCode}');
  print('BODY: ${response.body}');
  print('=======================================================');

  if (response.statusCode != 200) {
    throw Exception(
      'Error al obtener ruta: ${response.statusCode} - ${response.body}',
    );
  }

  try {
    final data = jsonDecode(response.body);

    print('================ GOOGLE ROUTES DECODED ================');
    print('DATA TYPE: ${data.runtimeType}');
    print('DATA: $data');

    final routesRaw = data['routes'];
    print('ROUTES TYPE: ${routesRaw.runtimeType}');
    print('ROUTES: $routesRaw');

    final routes = routesRaw as List?;

    if (routes == null || routes.isEmpty) {
      throw Exception('No se encontró una ruta');
    }

    final routeRaw = routes.first;
    print('ROUTE TYPE: ${routeRaw.runtimeType}');
    print('ROUTE: $routeRaw');

    final route = routeRaw as Map<String, dynamic>;

    final polylineRaw = route['polyline'];
    print('POLYLINE TYPE: ${polylineRaw.runtimeType}');
    print('POLYLINE: $polylineRaw');

    String polyline = '';

    if (polylineRaw is Map<String, dynamic>) {
      final encodedRaw = polylineRaw['encodedPolyline'];
      print('ENCODED POLYLINE TYPE: ${encodedRaw.runtimeType}');
      print('ENCODED POLYLINE: $encodedRaw');

      polyline = encodedRaw?.toString() ?? '';
    } else if (polylineRaw is String) {
      polyline = polylineRaw;
    } else {
      throw Exception('Formato inesperado de polyline: $polylineRaw');
    }

    if (polyline.isEmpty) {
      throw Exception('La API devolvió una ruta sin polyline');
    }

    final distanceRaw = route['distanceMeters'];
    print('DISTANCE TYPE: ${distanceRaw.runtimeType}');
    print('DISTANCE: $distanceRaw');

    final distanceMeters = (distanceRaw as num?)?.toInt() ?? 0;

    final durationRaw = route['duration'];
    print('DURATION TYPE: ${durationRaw.runtimeType}');
    print('DURATION: $durationRaw');

    final durationSeconds =
        _parseDurationToSeconds(durationRaw?.toString() ?? '0s');

    print('================ GOOGLE ROUTES RESULT =================');
    print('POLYLINE LENGTH: ${polyline.length}');
    print('DISTANCE METERS: $distanceMeters');
    print('DURATION SECONDS: $durationSeconds');
    print('=======================================================');

    return GoogleRouteResult(
      encodedPolyline: polyline,
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
    );
  } catch (e, stack) {
    print('================ GOOGLE ROUTES PARSE ERROR =============');
    print('ERROR: $e');
    print('STACK: $stack');
    print('RAW BODY: ${response.body}');
    print('=======================================================');

    rethrow;
  }
}

  Future<String> obtenerPolyline({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final ruta = await obtenerRuta(
      originLat: originLat,
      originLng: originLng,
      destLat: destLat,
      destLng: destLng,
    );

    return ruta.encodedPolyline;
  }

  int _parseDurationToSeconds(String value) {
    final cleaned = value.replaceAll('s', '').trim();
    final seconds = double.tryParse(cleaned) ?? 0;
    return seconds.round();
  }
}