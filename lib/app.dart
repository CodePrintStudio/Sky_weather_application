import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/weather/data/mock_weather_repository.dart';
import 'features/weather/data/weather_repository.dart';
import 'features/weather/presentation/home_shell.dart';
import 'features/weather/state/weather_controller.dart';

class SkyscapeApp extends StatefulWidget {
  const SkyscapeApp({super.key, this.repository, this.clock});

  /// Defaults to the offline [MockWeatherRepository].
  final WeatherRepository? repository;
  final DateTime Function()? clock;

  @override
  State<SkyscapeApp> createState() => _SkyscapeAppState();
}

class _SkyscapeAppState extends State<SkyscapeApp> {
  late final WeatherController _controller = WeatherController(
    widget.repository ?? MockWeatherRepository(),
    clock: widget.clock,
  );

  @override
  void initState() {
    super.initState();
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WeatherScope(
      controller: _controller,
      child: MaterialApp(
        title: 'SKYSCAPE',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const HomeShell(),
      ),
    );
  }
}
