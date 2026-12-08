import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wether_app/components/forecast_list_item.dart';
import 'package:wether_app/components/temperature_display.dart';
import 'package:wether_app/data/models/city_model.dart';
import 'package:wether_app/data/models/weather_model.dart';
import 'package:wether_app/helpers/app_theme.dart';
import 'package:wether_app/helpers/weather_mapper.dart';

/// A trimmed copy of a real Open-Meteo forecast response.
Map<String, dynamic> sampleForecastJson() => {
  'latitude': 9.947276,
  'longitude': 76.29921,
  'timezone': 'Asia/Kolkata',
  'current': {
    'time': '2026-12-08T11:30',
    'interval': 900,
    'temperature_2m': 31.7,
    'relative_humidity_2m': 53,
    'apparent_temperature': 37.1,
    'is_day': 1,
    'precipitation': 0.0,
    'weather_code': 2,
    'wind_speed_10m': 4.0,
  },
  'hourly': {
    'time': ['2026-12-08T10:00', '2026-12-08T11:00', '2026-12-08T12:00'],
    'temperature_2m': [30.1, 31.2, 32.0],
    'precipitation_probability': [10, 20, null],
    'weather_code': [1, 2, 3],
  },
  'daily': {
    'time': ['2026-12-08', '2026-12-09', '2026-12-10'],
    'weather_code': [51, 3, 95],
    'temperature_2m_max': [31.9, 32.7, 32.1],
    'temperature_2m_min': [25.9, 24.5, 23.5],
    'sunrise': ['2026-12-08T06:29', '2026-12-09T06:30', '2026-12-10T06:30'],
    'sunset': ['2026-12-08T18:03', '2026-12-09T18:03', '2026-12-10T18:04'],
  },
};

void main() {
  group('CityModel', () {
    test('parses a geocoding result', () {
      final city = CityModel.fromJson({
        'id': 1273874,
        'name': 'Kochi',
        'latitude': 9.93988,
        'longitude': 76.26022,
        'country': 'India',
        'admin1': 'Kerala',
      });
      expect(city.name, 'Kochi');
      expect(city.regionAndCountry, 'Kerala, India');
      expect(city.latitude, closeTo(9.94, 0.01));
    });

    test('throws when location is missing', () {
      expect(
        () => CityModel.fromJson({'name': 'Nowhere'}),
        throwsFormatException,
      );
    });
  });

  group('WeatherModel', () {
    test('parses current, hourly and daily data', () {
      final weather = WeatherModel.fromJson(sampleForecastJson());

      expect(weather.current.temperature, 31.7);
      expect(weather.current.humidity, 53);
      expect(weather.current.isDay, isTrue);
      expect(weather.hourly.length, 3);
      expect(weather.daily.length, 3);
      expect(weather.today!.sunrise, DateTime(2026, 12, 8, 6, 29));
    });

    test('nextHours starts at the current hour', () {
      final weather = WeatherModel.fromJson(sampleForecastJson());
      expect(weather.nextHours.first.time, DateTime(2026, 12, 8, 11));
      expect(weather.currentPrecipitationProbability, 20);
      // A null value in the list becomes null, not a crash.
      expect(weather.nextHours.last.precipitationProbability, isNull);
    });

    test('upcomingDays skips today', () {
      final weather = WeatherModel.fromJson(sampleForecastJson());
      expect(weather.upcomingDays.length, 2);
      expect(weather.upcomingDays.first.date, DateTime(2026, 12, 9));
    });

    test('optional current fields can be missing', () {
      final json = sampleForecastJson();
      (json['current'] as Map<String, dynamic>).remove('relative_humidity_2m');
      final weather = WeatherModel.fromJson(json);
      expect(weather.current.humidity, isNull);
    });

    test('throws FormatException when required data is missing', () {
      final json = sampleForecastJson()..remove('current');
      expect(() => WeatherModel.fromJson(json), throwsFormatException);
    });
  });

  group('WeatherMapper', () {
    test('maps WMO codes to readable text', () {
      expect(WeatherMapper.description(0), 'Clear sky');
      expect(WeatherMapper.description(1), 'Mainly clear');
      expect(WeatherMapper.description(2), 'Partly cloudy');
      expect(WeatherMapper.description(3), 'Overcast');
      expect(WeatherMapper.description(45), 'Fog');
      expect(WeatherMapper.description(53), 'Drizzle');
      expect(WeatherMapper.description(63), 'Rain');
      expect(WeatherMapper.description(73), 'Snow');
      expect(WeatherMapper.description(95), 'Thunderstorm');
      expect(WeatherMapper.description(12345), isNot(contains('12345')));
    });

    test('uses a moon icon at night', () {
      expect(WeatherMapper.icon(0, isDay: false), Icons.bedtime_outlined);
    });

    test('isDaytime uses real sunrise and sunset', () {
      final weather = WeatherModel.fromJson(sampleForecastJson());
      expect(weather.isDaytime(DateTime(2026, 12, 8, 6, 0)), isFalse);
      expect(weather.isDaytime(DateTime(2026, 12, 8, 12, 0)), isTrue);
      expect(weather.isDaytime(DateTime(2026, 12, 8, 18, 30)), isFalse);
    });

    test('formats values', () {
      expect(WeatherMapper.temperature(21.6), '22°');
      expect(WeatherMapper.time(DateTime(2026, 1, 1, 6, 5)), '06:05');
      expect(
        WeatherMapper.longDate(DateTime(2026, 12, 8)),
        'Tuesday, 8 December',
      );
    });
  });

  testWidgets('components do not overflow on a small screen', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final weather = WeatherModel.fromJson(sampleForecastJson());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TemperatureDisplay(
                  current: weather.current,
                  today: weather.today,
                ),
                ForecastListItem(forecast: weather.daily[2]),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('32°'), findsWidgets);
    expect(find.text('Partly cloudy'), findsOneWidget);
    expect(find.text('Thunderstorm'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
