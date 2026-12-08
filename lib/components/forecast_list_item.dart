import 'package:flutter/material.dart';

import '../data/models/weather_model.dart';
import '../helpers/app_theme.dart';
import '../helpers/weather_mapper.dart';

/// One row in the "Next 5 days" list: day, icon, condition, low and high.
class ForecastListItem extends StatelessWidget {
  final DailyForecast forecast;

  const ForecastListItem({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              WeatherMapper.shortWeekday(forecast.date),
              style: textTheme.titleMedium,
            ),
          ),
          Icon(
            WeatherMapper.icon(forecast.weatherCode),
            size: 20,
            color: AppColors.textPrimary,
          ),
          const SizedBox(width: 12),
          // Expanded + ellipsis keeps long descriptions from overflowing.
          Expanded(
            child: Text(
              WeatherMapper.description(forecast.weatherCode),
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 40,
            child: Text(
              WeatherMapper.temperature(forecast.minTemperature),
              textAlign: TextAlign.right,
              style: textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              WeatherMapper.temperature(forecast.maxTemperature),
              textAlign: TextAlign.right,
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
