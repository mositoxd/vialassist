import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/place_search_result.dart';

class GooglePlacesService {
  static const String _baseUrl =
      'https://places.googleapis.com/v1/places:searchText';

  final String? _apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];

  Future<List<PlaceSearchResult>> searchPlaces(String query) async {
    if (_apiKey == null || _apiKey!.isEmpty) {
      throw Exception('No se encontró GOOGLE_MAPS_API_KEY en el .env');
    }

    if (query.trim().isEmpty) return [];

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': _apiKey!,
        'X-Goog-FieldMask':
            'places.displayName,places.formattedAddress,places.location',
      },
      body: jsonEncode({
        'textQuery': query,
        'languageCode': 'es',
        'regionCode': 'BO',
        'pageSize': 5,
        'locationBias': {
          'circle': {
            'center': {
              'latitude': -17.7833,
              'longitude': -63.1821,
            },
            'radius': 50000.0
          }
        }
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Error al buscar lugares: ${response.statusCode} - ${response.body}',
      );
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List places = data['places'] ?? [];

    return places
        .map((item) => PlaceSearchResult.fromJson(item))
        .toList();
  }
}