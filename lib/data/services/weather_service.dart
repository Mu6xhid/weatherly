import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../models/city_model.dart';
import '../models/weather_model.dart';

/// An error with a message that is safe to show to the user.
class WeatherException implements Exception {
  final String message;

  const WeatherException(this.message);

  @override
  String toString() => message;
}

/// WeatherService is the only class that talks to the internet.
///
/// It sends HTTP requests, checks the response, decodes the JSON
/// and turns it into model objects (CityModel / WeatherModel).
/// Any problem is converted into a [WeatherException].
class WeatherService {
  /// Searches for cities that match [cityName].
  /// Returns an empty list when nothing matches.
  Future<List<CityModel>> searchCity(String cityName) async {
    final uri = ApiConfig.citySearchUri(cityName);
    final json = await _getJson(uri);

    // When there are no matches, Open-Meteo leaves out "results" completely.
    final results = json['results'];
    if (results == null) return [];
    if (results is! List) {
      throw const WeatherException(
        'Received unexpected city data. Please try again.',
      );
    }

    final cities = <CityModel>[];
    for (final item in results) {
      if (item is! Map<String, dynamic>) continue;
      try {
        cities.add(CityModel.fromJson(item));
      } on FormatException {
        // Skip one broken city instead of failing the whole search.
      }
    }
    return cities;
  }

  /// Fetches current weather and forecasts for a location.
  Future<WeatherModel> fetchWeather(double latitude, double longitude) async {
    final uri = ApiConfig.forecastUri(latitude, longitude);
    final json = await _getJson(uri);

    try {
      return WeatherModel.fromJson(json);
    } on FormatException {
      throw const WeatherException(
        'Some weather information is missing right now. Please try again.',
      );
    }
  }

  /// Sends a GET request and returns the decoded JSON object.
  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final http.Response response;

    // 1. Send the request.
    try {
      response = await http.get(uri).timeout(ApiConfig.requestTimeout);
    } on TimeoutException {
      throw const WeatherException(
        'The request took too long. Please check your connection and try again.',
      );
    } on http.ClientException {
      // Thrown when there is no internet connection or the server
      // cannot be reached.
      throw const WeatherException(
        'No internet connection. Please check your network and try again.',
      );
    }

    // 2. Check the HTTP status code (200 means OK).
    if (response.statusCode != 200) {
      throw WeatherException(
        'The weather service is unavailable (error ${response.statusCode}). '
        'Please try again later.',
      );
    }

    // 3. Decode the JSON text into a Dart Map.
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      throw const FormatException('Expected a JSON object');
    } on FormatException {
      throw const WeatherException(
        'Received invalid data from the weather service. Please try again.',
      );
    }
  }
}
