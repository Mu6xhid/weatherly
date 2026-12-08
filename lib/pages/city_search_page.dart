import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/weather_provider.dart';
import '../data/models/city_model.dart';
import '../helpers/app_theme.dart';

/// Lets the user search for a city and pick one.
///
/// This is a StatefulWidget only because it owns two local things:
/// the TextEditingController and a short "debounce" timer.
/// All search data lives in WeatherProvider.
class CitySearchPage extends StatefulWidget {
  const CitySearchPage({super.key});

  @override
  State<CitySearchPage> createState() => _CitySearchPageState();
}

class _CitySearchPageState extends State<CitySearchPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Waits until the user stops typing for a moment before searching.
  /// This avoids sending one request for every single letter.
  void _onSearchChanged(String text) {
    setState(() {}); // Updates the clear (x) button.
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      context.read<WeatherProvider>().searchCities(text);
    });
  }

  /// Search immediately when the keyboard "search" key is pressed.
  void _onSearchSubmitted(String text) {
    _debounceTimer?.cancel();
    context.read<WeatherProvider>().searchCities(text);
  }

  void _clearSearch() {
    _debounceTimer?.cancel();
    _searchController.clear();
    setState(() {});
    context.read<WeatherProvider>().searchCities('');
  }

  void _selectCity(CityModel city) {
    // Start loading the weather, then go back to the weather page,
    // which shows the loading state and then the new weather.
    context.read<WeatherProvider>().selectCity(city);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find a city')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.words,
              onChanged: _onSearchChanged,
              onSubmitted: _onSearchSubmitted,
              decoration: InputDecoration(
                hintText: 'Search for a city',
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.textSecondary,
                ),
                suffixIcon:
                    _searchController.text.isEmpty
                        ? null
                        : IconButton(
                          tooltip: 'Clear',
                          icon: const Icon(Icons.close),
                          onPressed: _clearSearch,
                        ),
              ),
            ),
          ),
          Expanded(
            child: Consumer<WeatherProvider>(
              builder: (context, provider, _) => _buildResults(provider),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(WeatherProvider provider) {
    // Searching...
    if (provider.isSearching) {
      return const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }

    // The request failed (no internet, server error...).
    if (provider.searchError != null) {
      return _MessageView(
        icon: Icons.cloud_off_outlined,
        title: 'Search failed',
        message: provider.searchError!,
        buttonLabel: 'Try again',
        onPressed: () => context.read<WeatherProvider>().retrySearch(),
      );
    }

    // Nothing searched yet (or the name is too short).
    if (!provider.hasSearched) {
      return const _MessageView(
        icon: Icons.location_city_outlined,
        title: 'Search for a city',
        message: 'Type at least 2 letters, for example "Kochi" or "Paris".',
      );
    }

    // The search worked but found nothing.
    if (provider.searchResults.isEmpty) {
      return _MessageView(
        icon: Icons.search_off,
        title: 'No cities found',
        message:
            'We couldn\'t find "${provider.lastSearchQuery}". Check the spelling and try again.',
      );
    }

    // Matching cities.
    final cities = provider.searchResults;
    return ListView.separated(
      itemCount: cities.length,
      separatorBuilder: (_, __) => const Divider(indent: 20, endIndent: 20),
      itemBuilder: (context, index) {
        final city = cities[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 4,
          ),
          title: Text(
            city.name,
            style: Theme.of(context).textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle:
              city.regionAndCountry.isEmpty
                  ? null
                  : Text(
                    city.regionAndCountry,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
          trailing: const Icon(
            Icons.arrow_forward,
            size: 18,
            color: AppColors.accent,
          ),
          onTap: () => _selectCity(city),
        );
      },
    );
  }
}

/// A centred icon + title + message, used for empty and error states.
class _MessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  const _MessageView({
    required this.icon,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 32),
      child: Column(
        children: [
          Icon(icon, size: 40, color: AppColors.accent),
          const SizedBox(height: 14),
          Text(
            title,
            style: textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          if (buttonLabel != null && onPressed != null) ...[
            const SizedBox(height: 20),
            FilledButton(onPressed: onPressed, child: Text(buttonLabel!)),
          ],
        ],
      ),
    );
  }
}
