import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../models/weather_condition.dart';

/// Full-screen gradient that cross-fades when the weather scene changes.
class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key, required this.condition});

  final WeatherCondition condition;

  @override
  Widget build(BuildContext context) {
    final palette = SkyPalette.of(condition);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Tokens.crossfade;
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedContainer(
          duration: duration,
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [palette.top, palette.bottom],
            ),
          ),
        ),
        AnimatedContainer(
          duration: duration,
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.38),
              radius: 0.75,
              colors: [
                palette.glow.withOpacity(0.55),
                palette.glow.withOpacity(0),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
