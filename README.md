# SKYSCAPE

A dark-navy Flutter weather showcase with a floating miniature Kuala Lumpur.
All data is **offline sample data** (`design/demo_weather.json`), not a live forecast.

## Run

```sh
flutter pub get
flutter run                      # any iOS / Android device or simulator
flutter analyze
flutter test                     # unit + widget tests
SKYSCAPE_SCREENSHOTS=1 flutter test test/screenshots/capture_test.dart   # writes screenshots/*.png
```

## Structure

```
lib/
  core/            theme tokens, typography, shared widgets (cards, vector weather icons)
  features/weather/
    models/        immutable WeatherSnapshot, Place, hourly/daily, label helpers
    data/          WeatherRepository interface + MockWeatherRepository
    state/         WeatherController (ChangeNotifier) + WeatherScope
    presentation/  Today, Forecast, Places screens, hero, nav, background
assets/images/     four transparent PNG heroes (sunny, cloudy, rain, night)
assets/fonts/      Space Grotesk + DM Sans (OFL notices included)
assets/models/     GLB scenes, kept for the optional 3D pass, not bundled yet
design/            tokens, sample data, reference screens
```

## Demo controls

* **Demo preview** chips at the bottom of Today switch Sunny / Cloudy / Storm / Night.
* Double-tap the hero to step through the same four scenes (handy for recording).
* Places: search, tap a city to show it, bookmark in results, swipe a saved place left to remove.

## Not done yet

* Real-time GLB orbit view: no renderer was verified on devices, so the hero is the PNG.
* Live weather provider and optional location permission.
# Sky_weather_application
# Sky_weather_application
