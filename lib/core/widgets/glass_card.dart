import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Rounded dark card with the shared border.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = Tokens.radiusCard,
    this.color,
    this.clip = Clip.none,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Clip clip;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? Tokens.surfaceRaised.withOpacity(0.86),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Tokens.border.withOpacity(0.8)),
      ),
      child: ClipRRect(
        clipBehavior: clip,
        borderRadius: BorderRadius.circular(radius),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
