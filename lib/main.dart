import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/weather_provider.dart';
import 'helpers/app_theme.dart';
import 'pages/weather_page.dart';

void main() {
  runApp(
    // Register WeatherProvider once, at the top of the app,
    // so every page below can read and watch it.
    ChangeNotifierProvider(
      create: (_) => WeatherProvider()..loadInitialWeather(),
      child: const WeatherlyApp(),
    ),
  );
}

class WeatherlyApp extends StatelessWidget {
  const WeatherlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weatherly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // Limit very large system font sizes so the layout does not overflow.
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: mediaQuery.textScaler.clamp(maxScaleFactor: 1.3),
          ),
          child: child!,
        );
      },
      home: const WeatherPage(),
    );
  }
}
