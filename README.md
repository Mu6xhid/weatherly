# Weatherly

Weatherly is a small, calm weather app built with Flutter. You can search for any city in the world and see its current weather, an hourly forecast and the next 5 days. All data is live, from the free [Open-Meteo](https://open-meteo.com) API.

The project is meant to be easy to read and explain. It uses a simple **MVC** structure with **Provider** for state management.

---

## Features

- **Current weather**: temperature, condition, icon, feels-like temperature, today's high and low.
- **Hourly forecast**: the next 24 hours in a horizontal list, with the chance of rain.
- **5-day forecast**: a compact list with the condition, low and high for each day.
- **Details**: humidity, wind speed, precipitation, chance of rain, sunrise and sunset.
- **City search**: search any city by name and pick it from the results (name, region, country).
- **Refresh**: refresh button in the app bar and pull-to-refresh.
- **Loading states**: a full-screen spinner on the first load and a thin progress bar while refreshing.
- **Error handling**: no internet, timeouts, server errors, invalid JSON and missing fields all show a readable message, with a **Try again** button where it helps.
- **Search states**: a hint before typing, a "No cities found" message and a retry option when the search fails.
- **Sun and moon icons**: hourly icons use the real sunrise and sunset times.
- **Small screens**: tested at 320 px wide. Long text is shortened with "…" and very large font settings are capped.
- **Fewer requests**: search waits until you stop typing, the same search is not repeated, refresh is ignored while a request is running, and late answers for an old city are ignored.

## Technologies

| What | Used for |
|------|----------|
| Flutter and Dart | UI and app logic |
| Material 3 | Widgets and theme |
| [provider](https://pub.dev/packages/provider) | State management (ChangeNotifier) |
| [http](https://pub.dev/packages/http) | REST API requests |
| Open-Meteo API | City search and weather data (no API key) |

There are no other packages: dates and numbers are formatted by hand in `WeatherMapper`.

## API information

Both APIs are free and need **no API key**.

**1. City search (geocoding)**

```
GET https://geocoding-api.open-meteo.com/v1/search?name={city}&count=5&language=en&format=json
```

It returns a `results` list with `name`, `country`, `admin1` (region), `latitude` and `longitude`. When nothing matches, the `results` key is **missing**, and the app treats that as an empty list.

**2. Weather forecast**

```
GET https://api.open-meteo.com/v1/forecast?latitude={lat}&longitude={lon}
    &current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m
    &hourly=temperature_2m,precipitation_probability,weather_code
    &daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset
    &timezone=auto
```

- `current` is a single object with the weather right now.
- `hourly` and `daily` are **column lists**: `time[i]`, `temperature_2m[i]` and so on all describe the same hour or day.
- `weather_code` is a WMO code (for example 0 = clear sky, 61 = light rain). `WeatherMapper` turns it into readable text and an icon.
- `timezone=auto` returns times in the city's local time.

All endpoint settings are in `lib/config/api_config.dart`.

## Folder structure

```
lib/
├── main.dart                      # App entry: registers WeatherProvider, sets the theme
├── config/
│   └── api_config.dart            # API hosts, query fields, timeout
├── data/
│   ├── models/                    # MODEL
│   │   ├── city_model.dart        # One city search result
│   │   └── weather_model.dart     # Current, hourly and daily weather
│   └── services/
│       └── weather_service.dart   # All HTTP requests and JSON decoding
├── controllers/                   # CONTROLLER
│   └── weather_provider.dart      # App state and actions (ChangeNotifier)
├── pages/                         # VIEW (screens)
│   ├── weather_page.dart          # Home: weather for the selected city
│   └── city_search_page.dart      # Search and pick a city
├── components/                    # VIEW (reusable widgets)
│   ├── temperature_display.dart   # Big temperature, icon, condition
│   ├── hourly_weather_item.dart   # One hour in the horizontal list
│   ├── forecast_list_item.dart    # One day in the 5-day list
│   └── weather_info_item.dart     # One tile in the details grid
└── helpers/
    ├── weather_mapper.dart        # WMO code → text/icon, date and number formatting
    └── app_theme.dart             # Colours, text styles and Material 3 theme
test/
└── widget_test.dart               # Model, mapper and layout tests
```

## Setup instructions

1. Install Flutter (3.29 or newer): https://docs.flutter.dev/get-started/install
2. Open a terminal in the project folder and install the packages:
   ```bash
   flutter pub get
   ```
3. Start an emulator or connect a phone, then run:
   ```bash
   flutter run
   ```
   You can also run it in Chrome with `flutter run -d chrome`.
4. Run the checks and tests:
   ```bash
   flutter analyze
   flutter test
   ```

The Android `INTERNET` permission and the macOS `network.client` entitlement are already added.

## Screenshots

| Home | Details | City search |
|------|---------|-------------|
| ![Home](screenshots/home.jpg) | ![Details](screenshots/details.jpg) | ![Search](screenshots/search.jpg) |

| No results | Offline error |
|------------|---------------|
| ![No results](screenshots/no_results.jpg) | ![Error](screenshots/error.jpg) |

## Design

The goal is a quiet, editorial look instead of the usual blue-gradient weather dashboard:

- Warm off-white background `#F7F5F0`, charcoal text `#292B2D`, muted orange accent `#D98A55`, light beige surfaces `#EEEAE2`.
- The temperature is the main element, set in a very light, large font.
- Small uppercase section labels, thin dividers and flat tiles with small corners. No glass effects, gradients or heavy shadows.

---

Weather data by [Open-Meteo.com](https://open-meteo.com) (CC BY 4.0).
