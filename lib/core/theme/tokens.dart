import 'package:flutter/material.dart';

import '../../features/weather/models/weather_condition.dart';

/// Design tokens from `design/tokens.json`.
abstract final class Tokens {
  static const background = Color(0xFF081227);
  static const surface = Color(0xFF11243C);
  static const surfaceRaised = Color(0xFF13253D);
  static const border = Color(0xFF365672);
  static const text = Color(0xFFF6FAFF);
  static const muted = Color(0xFFB8CDE1);
  static const accent = Color(0xFF93E6F4);
  static const sun = Color(0xFFFFCB73);
  static const cloud = Color(0xFFBDE7FF);

  static const displayFont = 'SpaceGrotesk';
  static const uiFont = 'DMSans';

  static const radiusChip = 12.0;
  static const radiusMetric = 18.0;
  static const radiusCard = 22.0;
  static const radiusNav = 24.0;

  /// Horizontal page padding (within the 16 to 24 px spacing range).
  static const pagePadding = 22.0;

  static const heroEntry = Duration(milliseconds: 550);
  static const crossfade = Duration(milliseconds: 550);
  static const floatCycle = Duration(milliseconds: 4500);
  static const stagger = Duration(milliseconds: 50);
  static const curve = Curves.easeOutCubic;
  static const floatAmplitude = 4.0;
}

/// Background gradient colors for one weather scene.
class SkyPalette {
  const SkyPalette(this.top, this.bottom, this.glow);
  final Color top;
  final Color bottom;
  final Color glow;

  static const _sunny =
      SkyPalette(Color(0xFF11243F), Color(0xFF081227), Color(0xFF2E758F));
  static const _rain =
      SkyPalette(Color(0xFF17213F), Color(0xFF0B1129), Color(0xFF4B568F));
  static const _cloudy =
      SkyPalette(Color(0xFF12283F), Color(0xFF081527), Color(0xFF3C607E));
  static const _night =
      SkyPalette(Color(0xFF111A38), Color(0xFF070B1D), Color(0xFF384470));

  static SkyPalette of(WeatherCondition c) => switch (c.scene) {
        WeatherCondition.rain => _rain,
        WeatherCondition.cloudy => _cloudy,
        WeatherCondition.night => _night,
        _ => _sunny,
      };
}
