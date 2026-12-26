import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../models/weather_condition.dart';

/// Transparent PNG hero that cross-fades between conditions.
///
/// Uses `BoxFit.contain` so the bundled alpha and aspect ratio are kept.
class HeroImage extends StatelessWidget {
  const HeroImage({super.key, required this.condition, required this.size});

  final WeatherCondition condition;
  final double size;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Tokens.crossfade;
    final scene = condition.scene;
    return SizedBox.square(
      dimension: size,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        child: Image.asset(
          scene.heroAsset,
          key: ValueKey(scene),
          width: size,
          height: size,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          semanticLabel: 'Miniature Kuala Lumpur city, ${scene.description}',
          errorBuilder: (context, error, stack) => Center(
            child: Icon(Icons.cloud_off_rounded,
                size: size / 3, color: Tokens.muted),
          ),
        ),
      ),
    );
  }
}
