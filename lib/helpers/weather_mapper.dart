import 'package:flutter/material.dart';

/// Turns raw API values into text and icons people can understand.
///
/// Open-Meteo describes the sky with WMO weather codes, e.g. 0 = clear sky,
/// 61 = slight rain. We never show these numbers to the user.
class WeatherMapper {
  /// Readable description for a WMO weather code.
  static String description(int weatherCode) {
    switch (weatherCode) {
      case 0:
        return 'Clear sky';
      case 1:
        return 'Mainly clear';
      case 2:
        return 'Partly cloudy';
      case 3:
        return 'Overcast';
      case 45:
        return 'Fog';
      case 48:
        return 'Freezing fog';
      case 51:
        return 'Light drizzle';
      case 53:
        return 'Drizzle';
      case 55:
        return 'Heavy drizzle';
      case 56:
      case 57:
        return 'Freezing drizzle';
      case 61:
        return 'Light rain';
      case 63:
        return 'Rain';
      case 65:
        return 'Heavy rain';
      case 66:
      case 67:
        return 'Freezing rain';
      case 71:
        return 'Light snow';
      case 73:
        return 'Snow';
      case 75:
        return 'Heavy snow';
      case 77:
        return 'Snow grains';
      case 80:
        return 'Light showers';
      case 81:
        return 'Rain showers';
      case 82:
        return 'Heavy showers';
      case 85:
      case 86:
        return 'Snow showers';
      case 95:
        return 'Thunderstorm';
      case 96:
      case 99:
        return 'Thunderstorm with hail';
      default:
        return 'Unsettled';
    }
  }

  /// A Material icon that matches the weather code.
  /// [isDay] lets us show a moon instead of a sun at night.
  static IconData icon(int weatherCode, {bool isDay = true}) {
    if (weatherCode == 0 || weatherCode == 1) {
      return isDay ? Icons.wb_sunny_outlined : Icons.bedtime_outlined;
    }
    if (weatherCode == 2) {
      return isDay ? Icons.wb_cloudy_outlined : Icons.nights_stay_outlined;
    }
    if (weatherCode == 3) return Icons.cloud; // filled = heavier sky
    if (weatherCode == 45 || weatherCode == 48) return Icons.foggy;
    if (weatherCode >= 51 && weatherCode <= 57) return Icons.grain;
    if (weatherCode >= 61 && weatherCode <= 67) {
      return Icons.water_drop_outlined;
    }
    if (weatherCode >= 71 && weatherCode <= 77) return Icons.ac_unit;
    if (weatherCode >= 80 && weatherCode <= 82) return Icons.umbrella_outlined;
    if (weatherCode == 85 || weatherCode == 86) return Icons.cloudy_snowing;
    if (weatherCode >= 95) return Icons.thunderstorm_outlined;
    return Icons.cloud_outlined;
  }

  // ---------------- Number and date formatting ----------------

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// 21.6 -> "22°"
  static String temperature(double value) => '${value.round()}°';

  /// 14:00 -> "14:00"
  static String time(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// "Mon", "Tue", ...
  static String shortWeekday(DateTime date) =>
      _weekdays[date.weekday - 1].substring(0, 3);

  /// "Tuesday, 8 December"
  static String longDate(DateTime date) =>
      '${_weekdays[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]}';
}
