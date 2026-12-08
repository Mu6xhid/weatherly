import 'package:flutter/material.dart';

import '../data/models/weather_model.dart';
import '../helpers/app_theme.dart';
import '../helpers/weather_mapper.dart';

/// The main "hero" section: date, big temperature, icon and condition.
class TemperatureDisplay extends StatelessWidget {
  final CurrentWeather current;
  final DailyForecast? today;

  const TemperatureDisplay({
    super.key,
    required this.current,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final feelsLike = current.feelsLike;
    final todayForecast = today;

    // Builds "Feels like 37°  ·  H 32°  L 26°" from the values we have.
    final summaryParts = <String>[
      if (feelsLike != null)
        'Feels like ${WeatherMapper.temperature(feelsLike)}',
      if (todayForecast != null)
        'H ${WeatherMapper.temperature(todayForecast.maxTemperature)}'
            '   L ${WeatherMapper.temperature(todayForecast.minTemperature)}',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${WeatherMapper.longDate(current.time)}  ·  ${WeatherMapper.time(current.time)}'
              .toUpperCase(),
          style: textTheme.labelSmall,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // FittedBox shrinks the number on very narrow screens
            // instead of overflowing.
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  WeatherMapper.temperature(current.temperature),
                  style: textTheme.displayLarge,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              WeatherMapper.icon(current.weatherCode, isDay: current.isDay),
              size: 72,
              color: AppColors.accent,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          WeatherMapper.description(current.weatherCode),
          style: textTheme.headlineSmall,
        ),
        if (summaryParts.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            summaryParts.join('   ·   '),
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
