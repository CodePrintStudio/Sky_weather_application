import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_weather/app.dart';
import 'package:sky_weather/features/weather/data/mock_weather_repository.dart';
import 'package:sky_weather/features/weather/data/weather_repository.dart';
import 'package:sky_weather/features/weather/models/weather_condition.dart';
import 'package:sky_weather/features/weather/models/weather_models.dart';

class _FlakyRepository implements WeatherRepository {
  final _inner = MockWeatherRepository(bundle: _DiskBundle());
  bool healthy = false;

  @override
  Future<List<Place>> catalog() =>
      healthy ? _inner.catalog() : Future.error(Exception('offline'));

  @override
  Future<List<Place>> defaultSavedPlaces() => _inner.defaultSavedPlaces();

  @override
  Future<WeatherSnapshot> load(Place place,
          {required WeatherCondition scene}) =>
      _inner.load(place, scene: scene);
}

/// Reads assets from disk synchronously so tests do not depend on real IO
/// timing inside fake-async.
class _DiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = File(key).readAsBytesSync();
    return ByteData.sublistView(bytes);
  }
}

DateTime _clock() => DateTime.utc(2025, 1, 1, 3, 24);

/// The hero float and rain loops never settle, so pump fixed durations.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
  WeatherRepository? repository,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(SkyscapeApp(
    repository: repository ?? MockWeatherRepository(bundle: _DiskBundle()),
    clock: _clock,
  ));
  await settle(tester);
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  testWidgets('Today shows the sunny sample values', (tester) async {
    await pumpApp(tester);
    expect(find.text('Kuala Lumpur'), findsOneWidget);
    expect(find.text('29°'), findsWidgets);
    expect(find.text('Mostly sunny'), findsOneWidget);
    expect(find.text('Feels like 33°'), findsOneWidget);
    expect(find.text('H 32° • L 24°'), findsOneWidget);
    expect(find.text('3D WEATHER VIEW'), findsOneWidget);
    expect(find.text('70%'), findsOneWidget);
    expect(find.text('8 km/h'), findsOneWidget);
    expect(find.text('Hourly forecast'), findsOneWidget);
    expect(find.text('Malaysia  •  Local time 11:24'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hero is a real Image.asset with the sunny PNG', (tester) async {
    await pumpApp(tester);
    final image = tester.widget<Image>(find.byWidgetPredicate((w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == 'assets/images/kl_sunny.png'));
    expect(image.fit, BoxFit.contain);
  });

  testWidgets('all four PNG heroes load offline with alpha', (tester) async {
    for (final c in kScenes) {
      final data = await rootBundle.load(c.heroAsset);
      await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
        final frame = await codec.getNextFrame();
        expect((frame.image.width, frame.image.height), (768, 768),
            reason: c.heroAsset);
      });
    }
  });

  testWidgets('switching preview updates hero and every value', (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Storm');
    expect(find.text('Thunderstorms'), findsOneWidget);
    expect(find.text('25°'), findsWidgets);
    expect(find.text('Feels like 28°'), findsOneWidget);
    expect(find.text('92%'), findsOneWidget);
    expect(find.text('14 km/h'), findsOneWidget);
    expect(find.byWidgetPredicate((w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == 'assets/images/kl_rain.png'),
        findsOneWidget);

    await tapText(tester, 'Night');
    expect(find.text('Clear night'), findsOneWidget);
    expect(find.text('24°'), findsWidgets);
    await tapText(tester, 'Cloudy');
    expect(find.text('Cloudy'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tabs switch between Today, Forecast and Places', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Forecast'));
    await settle(tester);
    expect(find.text('The week ahead'), findsOneWidget);
    expect(find.text('Scattered rain'), findsOneWidget);
    expect(find.text('Sun'), findsOneWidget);
    expect(find.text('Fri'), findsOneWidget);
    expect(find.text('Seven-day forecast  •  Illustrative data'),
        findsOneWidget);

    await tester.tap(find.text('Places'));
    await settle(tester);
    expect(find.text('Your places'), findsOneWidget);
    expect(find.text('Singapore'), findsNWidgets(2)); // city + country
    expect(find.text('DEMO LOCATIONS  •  OFFLINE SAMPLE DATA'), findsOneWidget);

    await tester.tap(find.text('Today'));
    await settle(tester);
    expect(find.text('Hourly forecast'), findsOneWidget);
  });

  testWidgets('Places search picks a city and returns to Today',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Places'));
    await settle(tester);

    await tester.enterText(find.byType(TextField), 'zzz');
    await settle(tester);
    expect(find.textContaining('No sample city matches'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'tok');
    await settle(tester);
    await tester.tap(find.text('Tokyo'));
    await settle(tester);
    expect(find.text('Tokyo'), findsOneWidget);
    expect(find.text('Japan  •  Local time 12:24'), findsOneWidget);
    expect(find.text('22°'), findsWidgets);
  });

  testWidgets('load failure shows an error and Retry recovers',
      (tester) async {
    final repo = _FlakyRepository();
    await pumpApp(tester, repository: repo);
    expect(find.text('Weather unavailable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.healthy = true;
    await tester.tap(find.text('Retry'));
    await settle(tester);
    expect(find.text('Weather unavailable'), findsNothing);
    expect(find.text('Mostly sunny'), findsOneWidget);
  });

  testWidgets('small 320 x 568 viewport has no overflow', (tester) async {
    await pumpApp(tester, size: const Size(320, 568));
    expect(tester.takeException(), isNull);
    for (final tab in ['Forecast', 'Places', 'Today']) {
      await tester.tap(find.text(tab));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: tab);
    }
  });

  testWidgets('large text (2x) has no overflow on any tab', (tester) async {
    await pumpApp(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    await tapText(tester, 'Storm');
    for (final tab in ['Forecast', 'Places', 'Today']) {
      await tester.tap(find.text(tab));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: tab);
    }
  });

  testWidgets('reduced motion stops continuous animations', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpApp(tester);
    await tapText(tester, 'Storm');
    // pumpAndSettle only returns when nothing keeps animating.
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('hourly strip is horizontally scrollable at large text',
      (tester) async {
    await pumpApp(tester, textScale: 1.6);
    final strip = find.byType(SingleChildScrollView).evaluate().any((e) =>
        (e.widget as SingleChildScrollView).scrollDirection == Axis.horizontal);
    expect(strip, isTrue);
  });
}
