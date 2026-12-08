/// Weather information for one city, built from the Open-Meteo forecast API.
///
/// The API response has three main parts:
/// - "current": the weather right now
/// - "hourly":  lists of values, one entry per hour
/// - "daily":   lists of values, one entry per day
class WeatherModel {
  final CurrentWeather current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  const WeatherModel({
    required this.current,
    required this.hourly,
    required this.daily,
  });

  /// Creates a WeatherModel from the whole forecast JSON response.
  /// Throws a FormatException if required data is missing.
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      current: CurrentWeather.fromJson(_readMap(json, 'current')),
      hourly: HourlyForecast.listFromJson(_readMap(json, 'hourly')),
      daily: DailyForecast.listFromJson(_readMap(json, 'daily')),
    );
  }

  /// Today's forecast (first day in the list), or null if it is missing.
  DailyForecast? get today => daily.isEmpty ? null : daily.first;

  /// The next 5 days after today.
  List<DailyForecast> get upcomingDays => daily.skip(1).take(5).toList();

  /// Hourly forecast starting from the current hour, for the next 24 hours.
  List<HourlyForecast> get nextHours {
    final currentHour = DateTime(
      current.time.year,
      current.time.month,
      current.time.day,
      current.time.hour,
    );
    return hourly
        .where((hour) => !hour.time.isBefore(currentHour))
        .take(24)
        .toList();
  }

  /// True if [time] is between that day's sunrise and sunset.
  /// Used to show a sun or a moon icon in the hourly forecast.
  bool isDaytime(DateTime time) {
    for (final day in daily) {
      final sunrise = day.sunrise;
      final sunset = day.sunset;
      if (sunrise == null || sunset == null) continue;

      final isSameDay =
          sunrise.year == time.year &&
          sunrise.month == time.month &&
          sunrise.day == time.day;
      if (isSameDay) {
        return !time.isBefore(sunrise) && time.isBefore(sunset);
      }
    }
    // Fallback if sunrise/sunset is missing for that day.
    return time.hour >= 6 && time.hour < 18;
  }

  /// Chance of rain for the current hour, if the API provided it.
  int? get currentPrecipitationProbability {
    final hours = nextHours;
    return hours.isEmpty ? null : hours.first.precipitationProbability;
  }
}

/// The weather right now.
class CurrentWeather {
  /// Local time of the city (the API uses timezone=auto).
  final DateTime time;
  final double temperature;
  final int weatherCode;
  final bool isDay;

  // These values are optional: if the API leaves one out,
  // the app shows "--" instead of crashing.
  final double? feelsLike;
  final int? humidity;
  final double? windSpeed;
  final double? precipitation;

  const CurrentWeather({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.isDay,
    this.feelsLike,
    this.humidity,
    this.windSpeed,
    this.precipitation,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      time: _readDateTime(json, 'time'),
      temperature: _readDouble(json, 'temperature_2m'),
      weatherCode: _readDouble(json, 'weather_code').toInt(),
      isDay: json['is_day'] != 0, // 1 = day, 0 = night
      feelsLike: _readOptionalDouble(json, 'apparent_temperature'),
      humidity: _readOptionalDouble(json, 'relative_humidity_2m')?.round(),
      windSpeed: _readOptionalDouble(json, 'wind_speed_10m'),
      precipitation: _readOptionalDouble(json, 'precipitation'),
    );
  }
}

/// The forecast for one hour.
class HourlyForecast {
  final DateTime time;
  final double temperature;
  final int weatherCode;
  final int? precipitationProbability;

  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    this.precipitationProbability,
  });

  /// The "hourly" JSON stores each value in its own list:
  /// { "time": [...], "temperature_2m": [...], "weather_code": [...] }
  /// Item number i of every list belongs to the same hour,
  /// so we walk through the lists and build one object per hour.
  static List<HourlyForecast> listFromJson(Map<String, dynamic> json) {
    final times = _readList(json, 'time');
    final temperatures = _readList(json, 'temperature_2m');
    final weatherCodes = _readList(json, 'weather_code');
    final rainChances =
        json['precipitation_probability'] is List
            ? json['precipitation_probability'] as List
            : const [];

    final forecasts = <HourlyForecast>[];
    for (var i = 0; i < times.length; i++) {
      final time = DateTime.tryParse('${times[i]}');
      final temperature = _itemAt(temperatures, i);
      final weatherCode = _itemAt(weatherCodes, i);

      // Skip an hour if its main values are missing.
      if (time == null || temperature is! num || weatherCode is! num) {
        continue;
      }

      final rainChance = _itemAt(rainChances, i);
      forecasts.add(
        HourlyForecast(
          time: time,
          temperature: temperature.toDouble(),
          weatherCode: weatherCode.toInt(),
          precipitationProbability:
              rainChance is num ? rainChance.round() : null,
        ),
      );
    }
    return forecasts;
  }
}

/// The forecast for one day.
class DailyForecast {
  final DateTime date;
  final int weatherCode;
  final double maxTemperature;
  final double minTemperature;
  final DateTime? sunrise;
  final DateTime? sunset;

  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTemperature,
    required this.minTemperature,
    this.sunrise,
    this.sunset,
  });

  /// Works the same way as [HourlyForecast.listFromJson].
  static List<DailyForecast> listFromJson(Map<String, dynamic> json) {
    final dates = _readList(json, 'time');
    final weatherCodes = _readList(json, 'weather_code');
    final maxTemperatures = _readList(json, 'temperature_2m_max');
    final minTemperatures = _readList(json, 'temperature_2m_min');
    final sunrises =
        json['sunrise'] is List ? json['sunrise'] as List : const [];
    final sunsets = json['sunset'] is List ? json['sunset'] as List : const [];

    final forecasts = <DailyForecast>[];
    for (var i = 0; i < dates.length; i++) {
      final date = DateTime.tryParse('${dates[i]}');
      final weatherCode = _itemAt(weatherCodes, i);
      final maxTemperature = _itemAt(maxTemperatures, i);
      final minTemperature = _itemAt(minTemperatures, i);

      if (date == null ||
          weatherCode is! num ||
          maxTemperature is! num ||
          minTemperature is! num) {
        continue;
      }

      forecasts.add(
        DailyForecast(
          date: date,
          weatherCode: weatherCode.toInt(),
          maxTemperature: maxTemperature.toDouble(),
          minTemperature: minTemperature.toDouble(),
          sunrise: DateTime.tryParse('${_itemAt(sunrises, i)}'),
          sunset: DateTime.tryParse('${_itemAt(sunsets, i)}'),
        ),
      );
    }
    return forecasts;
  }
}

// ---------------------------------------------------------------------------
// Small helpers for reading JSON safely.
// They throw a FormatException with a clear message when a required field
// is missing, instead of crashing with a confusing type error.
// ---------------------------------------------------------------------------

Map<String, dynamic> _readMap(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is Map<String, dynamic>) return value;
  throw FormatException('Missing weather data: "$key"');
}

List<dynamic> _readList(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is List) return value;
  throw FormatException('Missing weather data: "$key"');
}

double _readDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toDouble();
  throw FormatException('Missing weather data: "$key"');
}

double? _readOptionalDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is num ? value.toDouble() : null;
}

DateTime _readDateTime(Map<String, dynamic> json, String key) {
  final value = DateTime.tryParse('${json[key]}');
  if (value != null) return value;
  throw FormatException('Missing weather data: "$key"');
}

/// Returns list[index], or null if the list is too short.
dynamic _itemAt(List<dynamic> list, int index) {
  return index < list.length ? list[index] : null;
}
