import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/forecast_list_item.dart';
import '../components/hourly_weather_item.dart';
import '../components/temperature_display.dart';
import '../components/weather_info_item.dart';
import '../controllers/weather_provider.dart';
import '../data/models/weather_model.dart';
import '../helpers/app_theme.dart';
import '../helpers/weather_mapper.dart';
import 'city_search_page.dart';

/// The home page. Shows the weather for the selected city.
///
/// This page never makes HTTP requests itself. It only:
/// - reads state from WeatherProvider (with Consumer), and
/// - calls provider methods (with context.read) when the user taps something.
class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});

  void _openSearch(BuildContext context) {
    context.read<WeatherProvider>().clearSearch();
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CitySearchPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 20,
        // Only the title rebuilds when the city changes.
        title: Consumer<WeatherProvider>(
          builder: (context, provider, _) {
            final city = provider.selectedCity;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  city?.name ?? 'Weatherly',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (city != null && city.regionAndCountry.isNotEmpty)
                  Text(
                    city.regionAndCountry,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            );
          },
        ),
        actions: [
          IconButton(
            tooltip: 'Search city',
            icon: const Icon(Icons.search),
            onPressed: () => _openSearch(context),
          ),
          Consumer<WeatherProvider>(
            builder:
                (context, provider, _) => IconButton(
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh),
                  // Disabled while loading, so we never send two requests at once.
                  onPressed:
                      provider.isLoadingWeather || provider.selectedCity == null
                          ? null
                          : () =>
                              context.read<WeatherProvider>().refreshWeather(),
                ),
          ),
          const SizedBox(width: 8),
        ],
        // A thin progress bar while refreshing data that is already shown.
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: Consumer<WeatherProvider>(
            builder: (context, provider, _) {
              final isRefreshing =
                  provider.isLoadingWeather && provider.weather != null;
              return isRefreshing
                  ? const LinearProgressIndicator(minHeight: 2)
                  : const SizedBox(height: 2);
            },
          ),
        ),
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, provider, _) {
          final weather = provider.weather;

          // 1. First load: nothing to show yet.
          if (weather == null && provider.isLoadingWeather) {
            return _LoadingView(cityName: provider.selectedCity?.name);
          }

          // 2. Loading failed and there is no old data to show.
          if (weather == null && provider.weatherError != null) {
            return _ErrorView(
              message: provider.weatherError!,
              onRetry: () => context.read<WeatherProvider>().fetchWeather(),
            );
          }

          // 3. No city chosen yet.
          if (weather == null) {
            return _ErrorView(
              icon: Icons.location_city_outlined,
              message: 'Search for a city to see its weather.',
              buttonLabel: 'Search city',
              onRetry: () => _openSearch(context),
            );
          }

          // 4. We have weather data.
          return RefreshIndicator(
            color: AppColors.accent,
            onRefresh: () => context.read<WeatherProvider>().refreshWeather(),
            child: _WeatherContent(
              weather: weather,
              errorMessage: provider.weatherError,
            ),
          );
        },
      ),
    );
  }
}

/// The scrollable weather content.
class _WeatherContent extends StatelessWidget {
  final WeatherModel weather;

  /// Shown as a small banner when a refresh fails but old data is available.
  final String? errorMessage;

  const _WeatherContent({required this.weather, this.errorMessage});

  static const double _pagePadding = 20;

  @override
  Widget build(BuildContext context) {
    final current = weather.current;
    final today = weather.today;
    final hours = weather.nextHours;
    final upcomingDays = weather.upcomingDays;
    final rainChance = weather.currentPrecipitationProbability;

    return ListView(
      // Always scrollable so pull-to-refresh works on tall screens too.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 32),
      children: [
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              _pagePadding,
              0,
              _pagePadding,
              16,
            ),
            child: _ErrorBanner(
              message: errorMessage!,
              onRetry: () => context.read<WeatherProvider>().refreshWeather(),
            ),
          ),

        // Current weather.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _pagePadding),
          child: TemperatureDisplay(current: current, today: today),
        ),
        const SizedBox(height: 28),

        // Hourly forecast (horizontal scroll).
        if (hours.isNotEmpty) ...[
          const _SectionTitle('Hourly'),
          SizedBox(
            height: 116,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: _pagePadding - 6),
              itemCount: hours.length,
              separatorBuilder: (_, __) => const SizedBox(width: 4),
              itemBuilder:
                  (context, index) => HourlyWeatherItem(
                    forecast: hours[index],
                    isNow: index == 0,
                    isDay: weather.isDaytime(hours[index].time),
                  ),
            ),
          ),
          const SizedBox(height: 20),
        ],

        // Next 5 days.
        if (upcomingDays.isNotEmpty) ...[
          const _SectionTitle('Next 5 days'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _pagePadding),
            child: Column(
              children: [
                for (var i = 0; i < upcomingDays.length; i++) ...[
                  if (i > 0) const Divider(),
                  ForecastListItem(forecast: upcomingDays[i]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],

        // Details grid.
        const _SectionTitle('Details'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _pagePadding),
          child: _DetailsGrid(
            items: [
              WeatherInfoItem(
                icon: Icons.water_drop_outlined,
                label: 'Humidity',
                value: current.humidity != null ? '${current.humidity}%' : '--',
              ),
              WeatherInfoItem(
                icon: Icons.air,
                label: 'Wind',
                value:
                    current.windSpeed != null
                        ? '${current.windSpeed!.round()} km/h'
                        : '--',
              ),
              WeatherInfoItem(
                icon: Icons.grain,
                label: 'Precipitation',
                value:
                    current.precipitation != null
                        ? '${current.precipitation!.toStringAsFixed(1)} mm'
                        : '--',
              ),
              WeatherInfoItem(
                icon: Icons.umbrella_outlined,
                label: 'Chance of rain',
                value: rainChance != null ? '$rainChance%' : '--',
              ),
              WeatherInfoItem(
                icon: Icons.wb_twilight,
                label: 'Sunrise',
                value:
                    today?.sunrise != null
                        ? WeatherMapper.time(today!.sunrise!)
                        : '--',
              ),
              WeatherInfoItem(
                icon: Icons.bedtime_outlined,
                label: 'Sunset',
                value:
                    today?.sunset != null
                        ? WeatherMapper.time(today!.sunset!)
                        : '--',
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Center(
          child: Text(
            'Weather data by Open-Meteo.com',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

/// Small uppercase heading above each section, with a thin rule.
class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: 14),
          Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

/// Two tiles per row. The tile width is calculated from the screen width,
/// so it works on small and large screens.
class _DetailsGrid extends StatelessWidget {
  final List<Widget> items;

  const _DetailsGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    const spacing = 10.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - spacing) / 2;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items) SizedBox(width: itemWidth, child: item),
          ],
        );
      },
    );
  }
}

/// Full-screen loading state for the first load of a city.
class _LoadingView extends StatelessWidget {
  final String? cityName;

  const _LoadingView({this.cityName});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(height: 16),
          Text(
            cityName != null ? 'Fetching weather for $cityName…' : 'Loading…',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Full-screen error state with a retry button.
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final IconData icon;
  final String buttonLabel;

  const _ErrorView({
    required this.message,
    required this.onRetry,
    this.icon = Icons.cloud_off_outlined,
    this.buttonLabel = 'Try again',
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.accent),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: onRetry, child: Text(buttonLabel)),
          ],
        ),
      ),
    );
  }
}

/// A small inline message used when a refresh fails but old data is shown.
class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: const Border(
          left: BorderSide(color: AppColors.accent, width: 3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodySmall),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
