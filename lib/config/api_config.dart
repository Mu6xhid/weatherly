/// All API addresses and request settings live in one place,
/// so they are easy to find and change.
///
/// Weatherly uses the free Open-Meteo APIs. No API key is required.
class ApiConfig {
  // City search (geocoding) API:
  // https://geocoding-api.open-meteo.com/v1/search?name={city}&count=5&language=en&format=json
  static const String geocodingHost = 'geocoding-api.open-meteo.com';
  static const String geocodingPath = '/v1/search';

  // Weather forecast API:
  // https://api.open-meteo.com/v1/forecast?latitude={lat}&longitude={lon}&current=...
  static const String forecastHost = 'api.open-meteo.com';
  static const String forecastPath = '/v1/forecast';

  /// How many cities the search returns.
  static const int searchResultCount = 5;

  /// The weather values we ask Open-Meteo for.
  static const String currentFields =
      'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,'
      'precipitation,weather_code,wind_speed_10m';
  static const String hourlyFields =
      'temperature_2m,precipitation_probability,weather_code';
  static const String dailyFields =
      'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset';

  /// Give up on a request if the server does not answer in time.
  static const Duration requestTimeout = Duration(seconds: 12);

  /// Builds the city search address, e.g. for "New York".
  /// Uri.https takes care of encoding spaces and special characters.
  static Uri citySearchUri(String cityName) {
    return Uri.https(geocodingHost, geocodingPath, {
      'name': cityName,
      'count': '$searchResultCount',
      'language': 'en',
      'format': 'json',
    });
  }

  /// Builds the forecast address for a latitude/longitude pair.
  static Uri forecastUri(double latitude, double longitude) {
    return Uri.https(forecastHost, forecastPath, {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'current': currentFields,
      'hourly': hourlyFields,
      'daily': dailyFields,
      'timezone': 'auto',
    });
  }
}
