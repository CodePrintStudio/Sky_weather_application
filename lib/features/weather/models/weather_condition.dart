/// Weather conditions used by icons, hourly and weekly data.
///
/// Only [sunny], [cloudy], [rain] and [night] have a 3D hero scene.
enum WeatherCondition {
  sunny,
  partly,
  cloudy,
  rain,
  night;

  /// Parses a JSON condition name. Unknown values fall back to [cloudy].
  static WeatherCondition parse(String? value) {
    for (final c in WeatherCondition.values) {
      if (c.name == value) return c;
    }
    return WeatherCondition.cloudy;
  }

  /// The hero scene that represents this condition.
  WeatherCondition get scene => switch (this) {
        partly => sunny,
        _ => this,
      };

  /// Short label used in the demo preview selector.
  String get previewLabel => switch (this) {
        sunny || partly => 'Sunny',
        cloudy => 'Cloudy',
        rain => 'Storm',
        night => 'Night',
      };

  /// Bundled transparent PNG hero for this condition.
  String get heroAsset => 'assets/images/kl_${scene.name}.png';

  /// Human-readable description for accessibility labels.
  String get description => switch (this) {
        sunny => 'sunny',
        partly => 'partly cloudy',
        cloudy => 'cloudy',
        rain => 'rain',
        night => 'clear night',
      };
}

/// The four conditions that have a hero scene, in preview order.
const kScenes = [
  WeatherCondition.sunny,
  WeatherCondition.cloudy,
  WeatherCondition.rain,
  WeatherCondition.night,
];
