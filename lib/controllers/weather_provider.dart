import 'package:flutter/foundation.dart';

import '../data/models/city_model.dart';
import '../data/models/weather_model.dart';
import '../data/services/weather_service.dart';

/// WeatherProvider is the controller of the app.
///
/// It keeps the app state (selected city, weather, loading, errors and
/// search results). The UI calls its methods, and after every change it calls
/// notifyListeners() so the widgets that watch it rebuild.
class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  /// The city shown when the app starts.
  static const CityModel defaultCity = CityModel(
    id: 2643743,
    name: 'London',
    country: 'United Kingdom',
    region: 'England',
    latitude: 51.50853,
    longitude: -0.12574,
  );

  // ---------------- Weather state ----------------

  CityModel? _selectedCity;
  WeatherModel? _weather;
  bool _isLoadingWeather = false;
  String? _weatherError;

  CityModel? get selectedCity => _selectedCity;
  WeatherModel? get weather => _weather;
  bool get isLoadingWeather => _isLoadingWeather;
  String? get weatherError => _weatherError;

  // ---------------- Search state ----------------

  List<CityModel> _searchResults = [];
  bool _isSearching = false;
  String? _searchError;
  String _lastSearchQuery = '';
  bool _hasSearched = false;

  List<CityModel> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  String? get searchError => _searchError;
  String get lastSearchQuery => _lastSearchQuery;

  /// True once a search has finished, so the page can show "no matches".
  bool get hasSearched => _hasSearched;

  // ---------------- Weather methods ----------------

  /// Called once when the app starts.
  Future<void> loadInitialWeather() => selectCity(defaultCity);

  /// Chooses a new city and loads its weather.
  Future<void> selectCity(CityModel city) async {
    _selectedCity = city;
    _weather = null; // Old weather belongs to the previous city.
    await fetchWeather();
  }

  /// Pull-to-refresh / refresh button.
  /// Does nothing if a request is already running.
  Future<void> refreshWeather() async {
    if (_isLoadingWeather) return;
    await fetchWeather();
  }

  /// Loads weather for the selected city.
  Future<void> fetchWeather() async {
    final city = _selectedCity;
    if (city == null) return;

    _isLoadingWeather = true;
    _weatherError = null;
    notifyListeners(); // Show the loading indicator.

    try {
      final result = await _weatherService.fetchWeather(
        city.latitude,
        city.longitude,
      );

      // The user may have picked another city while we were waiting.
      // In that case this old answer is ignored.
      if (city != _selectedCity) return;
      _weather = result;
    } on WeatherException catch (error) {
      if (city != _selectedCity) return;
      _weatherError = error.message;
    } catch (error) {
      if (city != _selectedCity) return;
      _weatherError = 'Something went wrong. Please try again.';
    }

    _isLoadingWeather = false;
    notifyListeners(); // Show the new weather or the error.
  }

  // ---------------- Search methods ----------------

  /// Searches cities by name.
  Future<void> searchCities(String query) async {
    final cityName = query.trim();

    // Do not repeat a search that already succeeded.
    if (cityName == _lastSearchQuery && _hasSearched && _searchError == null) {
      return;
    }
    _lastSearchQuery = cityName;

    // Very short names are not valid city names, so don't call the API.
    if (cityName.length < 2) {
      _searchResults = [];
      _searchError = null;
      _isSearching = false;
      _hasSearched = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _searchError = null;
    notifyListeners();

    try {
      final cities = await _weatherService.searchCity(cityName);

      // If the user kept typing, a newer search is running. Ignore this one.
      if (cityName != _lastSearchQuery) return;
      _searchResults = cities;
      _hasSearched = true;
    } on WeatherException catch (error) {
      if (cityName != _lastSearchQuery) return;
      _searchResults = [];
      _searchError = error.message;
    } catch (error) {
      if (cityName != _lastSearchQuery) return;
      _searchResults = [];
      _searchError = 'Something went wrong. Please try again.';
    }

    _isSearching = false;
    notifyListeners();
  }

  /// Runs the last search again (used by the retry button).
  Future<void> retrySearch() => searchCities(_lastSearchQuery);

  /// Resets the search page before it opens.
  void clearSearch() {
    _searchResults = [];
    _isSearching = false;
    _searchError = null;
    _lastSearchQuery = '';
    _hasSearched = false;
    notifyListeners();
  }
}
