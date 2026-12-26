// Renders the real app widgets at 390 x 844 @3x (1170 x 2532) into
// screenshots/*.png. Skipped unless SKYSCAPE_SCREENSHOTS=1:
//
//   SKYSCAPE_SCREENSHOTS=1 flutter test test/screenshots/capture_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_weather/app.dart';
import 'package:sky_weather/features/weather/data/mock_weather_repository.dart';
import 'package:sky_weather/features/weather/models/weather_condition.dart';

class _DiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());
}

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await loader.load();
}

Future<void> _pumpFrames(WidgetTester tester, [int n = 8]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  final enabled = Platform.environment['SKYSCAPE_SCREENSHOTS'] == '1';

  testWidgets('capture screenshots', (tester) async {
    await _loadFont('DMSans', [
      'assets/fonts/dm-sans/DMSans_400Regular.ttf',
      'assets/fonts/dm-sans/DMSans_700Bold.ttf',
    ]);
    await _loadFont('SpaceGrotesk', [
      'assets/fonts/space-grotesk/SpaceGrotesk_400Regular.ttf',
      'assets/fonts/space-grotesk/SpaceGrotesk_700Bold.ttf',
    ]);
    final root = Platform.environment['FLUTTER_ROOT'];
    if (root != null) {
      await _loadFont('MaterialIcons', [
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ]);
    }

    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: key,
      child: SkyscapeApp(
        repository: MockWeatherRepository(bundle: _DiskBundle()),
        clock: () => DateTime.utc(2025, 1, 1, 3, 24),
      ),
    ));
    await _pumpFrames(tester, 2);

    // Decode the hero PNGs for real so they paint in the capture.
    await tester.runAsync(() async {
      for (final c in kScenes) {
        await precacheImage(
            AssetImage(c.heroAsset), tester.element(find.byType(Scaffold)));
      }
    });

    Future<void> shot(String name) async {
      // Scroll every list back to the top so the capture matches the references.
      for (final e in find.byType(Scrollable).evaluate()) {
        (tester.state(find.byElementPredicate((x) => x == e)) as ScrollableState).position.jumpTo(0);
      }
      await _pumpFrames(tester);
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 3);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('screenshots/$name.png')
          ..createSync(recursive: true);
        file.writeAsBytesSync(data!.buffer.asUint8List());
      });
    }

    Future<void> tap(String text) async {
      await tester.ensureVisible(find.text(text).first);
      await tester.tap(find.text(text).first);
      await _pumpFrames(tester);
    }

    await shot('today_sunny');
    await tap('Cloudy');
    await shot('today_cloudy');
    await tap('Storm');
    await shot('today_storm');
    await tap('Night');
    await shot('today_night');
    await tap('Sunny');
    await tap('Forecast');
    await shot('forecast');
    await tap('Places');
    await shot('places');
  }, skip: !enabled);
}
