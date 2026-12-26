import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/weather_condition.dart';
import '../models/weather_models.dart';
import 'weather_repository.dart';

/// Offline sample data read from `design/demo_weather.json`.
class MockWeatherRepository implements WeatherRepository {
  MockWeatherRepository({AssetBundle? bundle, this.assetPath = defaultAsset})
      : _bundle = bundle ?? rootBundle;

  static const defaultAsset = 'design/demo_weather.json';

  /// Default city of the app.
  static const kualaLumpur = Place(
    city: 'Kuala Lumpur',
    country: 'Malaysia',
    condition: WeatherCondition.sunny,
    temperature: 29,
    utcOffsetMinutes: 480,
  );

  static const _offsets = {
    'Singapore': 480,
    'Nagercoil': 330,
    'Dubai': 240,
  };

  static const _extraCities = [
    Place(
      city: 'Tokyo',
      country: 'Japan',
      condition: WeatherCondition.cloudy,
      temperature: 22,
      utcOffsetMinutes: 540,
    ),
    Place(
      city: 'London',
      country: 'United Kingdom',
      condition: WeatherCondition.rain,
      temperature: 15,
      utcOffsetMinutes: 0,
    ),
    Place(
      city: 'Sydney',
      country: 'Australia',
      condition: WeatherCondition.night,
      temperature: 18,
      utcOffsetMinutes: 600,
    ),
  ];

  final AssetBundle _bundle;
  final String assetPath;
  Map<String, dynamic>? _json;

  Future<Map<String, dynamic>> _data() async {
    return _json ??=
        jsonDecode(await _bundle.loadString(assetPath)) as Map<String, dynamic>;
  }

  @override
  Future<List<Place>> defaultSavedPlaces() async {
    final json = await _data();
    return [
      for (final p in json['savedPlaces'] as List<dynamic>)
        _withOffset(Place.fromJson(p as Map<String, dynamic>)),
    ];
  }

  Place _withOffset(Place p) => Place(
        city: p.city,
        country: p.country,
        condition: p.condition,
        temperature: p.temperature,
        utcOffsetMinutes: _offsets[p.city] ?? 0,
      );

  @override
  Future<List<Place>> catalog() async {
    final saved = await defaultSavedPlaces();
    return [kualaLumpur, ...saved, ..._extraCities];
  }

  @override
  Future<WeatherSnapshot> load(
    Place place, {
    required WeatherCondition scene,
  }) async {
    final json = await _data();
    final conditions = json['conditions'] as Map<String, dynamic>;
    final key = scene.scene.name;
    final c = conditions[key] as Map<String, dynamic>?;
    if (c == null) {
      throw FormatException('Missing sample data for "$key"');
    }
    // Other cities reuse the scene values, shifted to their own temperature.
    final base = conditions[place.condition.scene.name] as Map<String, dynamic>;
    final delta = place.temperature - (base['temperature'] as num).round();
    int v(String k) => (c[k] as num).round();

    final hourly = [
      for (final h in (json['hourlyByCondition'] as Map<String, dynamic>)[key]
          as List<dynamic>)
        _shiftHour(HourlyForecast.fromJson(h as Map<String, dynamic>), delta),
    ];

    var weekly = [
      for (final d in json['weekly'] as List<dynamic>)
        DailyForecast.fromJson(d as Map<String, dynamic>),
    ];
    weekly = [
      for (var i = 0; i < weekly.length; i++)
        i == 0
            ? weekly[i].copyWith(
                condition: scene.scene,
                low: v('low') + delta,
                high: v('high') + delta,
              )
            : weekly[i].copyWith(
                low: weekly[i].low + delta,
                high: weekly[i].high + delta,
              ),
    ];

    final next = weekly[1];
    return WeatherSnapshot(
      place: place,
      condition: scene.scene,
      label: c['label'] as String,
      temperature: v('temperature') + delta,
      feelsLike: v('feelsLike') + delta,
      high: v('high') + delta,
      low: v('low') + delta,
      humidity: v('humidity'),
      windKmh: v('windKmh'),
      uv: v('uv'),
      hourly: hourly,
      weekly: weekly,
      tomorrow: TomorrowOutlook(
        temperature: next.high - 2,
        label: _tomorrowLabel(next.condition),
        condition: next.condition,
      ),
      isSample: true,
    );
  }

  HourlyForecast _shiftHour(HourlyForecast h, int delta) => HourlyForecast(
        time: h.time,
        temperature: h.temperature + delta,
        condition: h.condition,
      );

  String _tomorrowLabel(WeatherCondition c) => switch (c) {
        WeatherCondition.rain => 'Scattered rain',
        WeatherCondition.cloudy => 'Cloudy',
        WeatherCondition.partly => 'Partly cloudy',
        WeatherCondition.night => 'Clear night',
        WeatherCondition.sunny => 'Mostly sunny',
      };
}
