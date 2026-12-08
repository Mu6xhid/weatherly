/// One city returned by the Open-Meteo geocoding (city search) API.
///
/// Example JSON item:
/// {
///   "id": 1273874, "name": "Kochi", "latitude": 9.93988, "longitude": 76.26022,
///   "country": "India", "admin1": "Kerala", ...
/// }
class CityModel {
  final int id;
  final String name;
  final String country;

  /// State / province / region, e.g. "Kerala". Can be empty.
  final String region;
  final double latitude;
  final double longitude;

  const CityModel({
    required this.id,
    required this.name,
    required this.country,
    required this.region,
    required this.latitude,
    required this.longitude,
  });

  /// Creates a CityModel from one item of the "results" list.
  /// Throws a FormatException if the important fields are missing.
  factory CityModel.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final latitude = json['latitude'];
    final longitude = json['longitude'];

    if (name is! String || latitude is! num || longitude is! num) {
      throw const FormatException('City data is missing name or location.');
    }

    return CityModel(
      id: json['id'] is int ? json['id'] as int : 0,
      name: name,
      country: json['country'] is String ? json['country'] as String : '',
      region: json['admin1'] is String ? json['admin1'] as String : '',
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
    );
  }

  /// Text shown under the city name, e.g. "Kerala, India".
  String get regionAndCountry {
    final parts = [region, country].where((part) => part.isNotEmpty);
    return parts.join(', ');
  }
}
