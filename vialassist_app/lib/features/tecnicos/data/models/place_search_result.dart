class PlaceSearchResult {
  final String displayName;
  final String formattedAddress;
  final double lat;
  final double lng;

  PlaceSearchResult({
    required this.displayName,
    required this.formattedAddress,
    required this.lat,
    required this.lng,
  });

  factory PlaceSearchResult.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>? ?? {};

    return PlaceSearchResult(
      displayName: (json['displayName']?['text'] ?? 'Lugar').toString(),
      formattedAddress: (json['formattedAddress'] ?? '').toString(),
      lat: (location['latitude'] as num?)?.toDouble() ?? 0,
      lng: (location['longitude'] as num?)?.toDouble() ?? 0,
    );
  }
}