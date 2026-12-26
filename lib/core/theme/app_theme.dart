import 'package:flutter/material.dart';

import 'tokens.dart';

/// Typography helpers. Display = Space Grotesk, UI = DM Sans.
abstract final class AppText {
  static TextStyle display(double size, {Color color = Tokens.text}) =>
      TextStyle(
        fontFamily: Tokens.displayFont,
        fontWeight: FontWeight.w700,
        fontSize: size,
        height: 1.1,
        color: color,
      );

  static TextStyle ui(
    double size, {
    Color color = Tokens.text,
    FontWeight weight = FontWeight.w400,
    double? letterSpacing,
  }) =>
      TextStyle(
        fontFamily: Tokens.uiFont,
        fontWeight: weight,
        fontSize: size,
        height: 1.25,
        color: color,
        letterSpacing: letterSpacing,
      );
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Tokens.accent,
    brightness: Brightness.dark,
  ).copyWith(
    surface: Tokens.surface,
    primary: Tokens.accent,
    onSurface: Tokens.text,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Tokens.background,
    fontFamily: Tokens.uiFont,
    canvasColor: Colors.transparent,
    splashFactory: NoSplash.splashFactory,
  );
}
