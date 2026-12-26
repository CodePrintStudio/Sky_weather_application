import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_weather/features/weather/data/mock_weather_repository.dart';
import 'package:sky_weather/features/weather/data/weather_repository.dart';
import 'package:sky_weather/features/weather/models/weather_condition.dart';
import 'package:sky_weather/features/weather/models/weather_models.dart';
import 'package:sky_weather/features/weather/state/weather_controller.dart';

/// Throws until [healthy] is set, to exercise error and retry.
class FlakyRepository implements WeatherRepository {
  FlakyRepository(this.inner);
  final WeatherRepository inner;
  bool healthy = false;

  @override
  Future<List<Place>> catalog() async =>
      healthy ? inner.catalog() : throw Exception('offline');

  @override
  Future<List<Place>> defaultSavedPlaces() => inner.defaultSavedPlaces();

  @override
  Future<WeatherSnapshot> load(Place place,
          {required WeatherCondition scene}) =>
      inner.load(place, scene: scene);
}

class EmptyBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(utf8.encode('{"conditions":{}}')));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MockWeatherRepository', () {
    final repo = MockWeatherRepository();

    test('sunny snapshot matches demo_weather.json', () async {
      final s = await repo.load(MockWeatherRepository.kualaLumpur,
          scene: WeatherCondition.sunny);
      expect(s.temperature, 29);
      expect(s.feelsLike, 33);
      expect((s.high, s.low), (32, 24));
      expect(s.label, 'Mostly sunny');
      expect((s.humidity, s.windKmh, s.uv), (70, 8, 7));
      expect(s.hourly.map((h) => h.temperature), [29, 30, 31, 29, 27]);
      expect(s.weekly, hasLength(7));
      expect(s.isSample, isTrue);
    });

    test('rain, cloudy and night values update together', () async {
      final rain = await repo.load(MockWeatherRepository.kualaLumpur,
          scene: WeatherCondition.rain);
      expect((rain.temperature, rain.label), (25, 'Thunderstorms'));
      expect(rain.weekly.first.condition, WeatherCondition.rain);
      expect(rain.weekly.first.high, 29);
      final night = await repo.load(MockWeatherRepository.kualaLumpur,
          scene: WeatherCondition.night);
      expect((night.temperature, night.uv), (24, 0));
      expect(night.hourly[1].time, '12 AM');
    });

    test('tomorrow summary comes from the second weekly day', () async {
      final s = await repo.load(MockWeatherRepository.kualaLumpur,
          scene: WeatherCondition.sunny);
      expect(s.tomorrow.temperature, 27);
      expect(s.tomorrow.label, 'Scattered rain');
      expect(s.tomorrow.condition, WeatherCondition.rain);
    });

    test('other cities shift temperatures by their own offset', () async {
      final places = await repo.defaultSavedPlaces();
      final dubai = places.firstWhere((p) => p.city == 'Dubai');
      final s = await repo.load(dubai, scene: dubai.condition);
      expect(s.temperature, 24);
      expect(s.high, 27);
    });

    test('malformed data throws instead of returning garbage', () {
      final bad = MockWeatherRepository(bundle: EmptyBundle());
      expect(
        bad.load(MockWeatherRepository.kualaLumpur,
            scene: WeatherCondition.sunny),
        throwsA(anything),
      );
    });
  });

  group('WeatherController', () {
    late WeatherController c;
    setUp(() async {
      c = WeatherController(
        MockWeatherRepository(),
        clock: () => DateTime.utc(2025, 1, 1, 3, 24),
      );
      await c.initialize();
    });
    tearDown(() => c.dispose());

    test('defaults to Kuala Lumpur sunny with local time', () {
      expect(c.status, LoadStatus.ready);
      expect(c.snapshot!.place.city, 'Kuala Lumpur');
      expect(c.localTime, '11:24');
      expect(c.savedPlaces.map((p) => p.city),
          ['Singapore', 'Nagercoil', 'Dubai']);
    });

    test('setScene swaps every sample value', () async {
      await c.setScene(WeatherCondition.rain);
      expect(c.snapshot!.temperature, 25);
      expect(c.snapshot!.condition, WeatherCondition.rain);
    });

    test('search, select and save', () async {
      c.setQuery('tok');
      expect(c.searchResults.map((p) => p.city), ['Tokyo']);
      c.setQuery('zzz');
      expect(c.searchResults, isEmpty);

      final tokyo = (await MockWeatherRepository().catalog())
          .firstWhere((p) => p.city == 'Tokyo');
      c.toggleSaved(tokyo);
      expect(c.isSaved(tokyo), isTrue);
      c.toggleSaved(tokyo);
      expect(c.isSaved(tokyo), isFalse);

      await c.selectPlace(tokyo);
      expect(c.snapshot!.place.city, 'Tokyo');
      expect(c.snapshot!.temperature, 22);
      expect(c.scene, WeatherCondition.cloudy);
      expect(c.query, isEmpty);
    });

    test('error state then retry recovers', () async {
      final flaky = FlakyRepository(MockWeatherRepository());
      final fc = WeatherController(flaky);
      await fc.initialize();
      expect(fc.status, LoadStatus.error);
      flaky.healthy = true;
      await fc.initialize();
      expect(fc.status, LoadStatus.ready);
      fc.dispose();
    });
  });
}
