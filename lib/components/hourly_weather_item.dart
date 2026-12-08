import 'package:flutter/material.dart';

import '../data/models/weather_model.dart';
import '../helpers/app_theme.dart';
import '../helpers/weather_mapper.dart';

/// One column in the horizontal hourly forecast: time, icon, temperature
/// and chance of rain.
class HourlyWeatherItem extends StatelessWidget {
  final HourlyForecast forecast;

  /// True for the first item, which is labelled "Now" and highlighted.
  final bool isNow;

  /// Whether the sun is up at this hour (sun or moon icon).
  final bool isDay;

  const HourlyWeatherItem({
    super.key,
    required this.forecast,
    required this.isDay,
    this.isNow = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rainChance = forecast.precipitationProbability;

    return Container(
      width: 64,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: isNow ? AppColors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isNow ? 'Now' : WeatherMapper.time(forecast.time),
            style: textTheme.bodySmall?.copyWith(
              color: isNow ? AppColors.textPrimary : AppColors.textSecondary,
              fontWeight: isNow ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          Icon(
            WeatherMapper.icon(forecast.weatherCode, isDay: isDay),
            size: 22,
            color: AppColors.textPrimary,
          ),
          Text(
            WeatherMapper.temperature(forecast.temperature),
            style: textTheme.titleMedium,
          ),
          Text(
            // Only show rain chance when there is some.
            rainChance != null && rainChance > 0 ? '$rainChance%' : ' ',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.accent,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
