import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../models/weather_condition.dart';
import 'hero_image.dart';

/// Today hero: entry animation, slow float, orbit ring and optional rain.
class HeroScene extends StatefulWidget {
  const HeroScene({super.key, required this.condition});

  static const height = 205.0;
  static const imageSize = 260.0;

  final WeatherCondition condition;

  @override
  State<HeroScene> createState() => _HeroSceneState();
}

class _HeroSceneState extends State<HeroScene>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _entry =
      AnimationController(vsync: this, duration: Tokens.heroEntry);
  late final Animation<double> _curved =
      CurvedAnimation(parent: _entry, curve: Tokens.curve);
  late final AnimationController _float =
      AnimationController(vsync: this, duration: Tokens.floatCycle);
  late final AnimationController _rain = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  bool _reduceMotion = false;
  bool _foreground = true;
  bool _entered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!_entered) {
      _entered = true;
      _reduceMotion ? _entry.value = 1 : _entry.forward();
    }
    _syncLoops();
  }

  @override
  void didUpdateWidget(HeroScene old) {
    super.didUpdateWidget(old);
    _syncLoops();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _syncLoops();
  }

  /// Runs continuous animations only while visible and motion is allowed.
  void _syncLoops() {
    final run = _foreground && !_reduceMotion;
    if (run && !_float.isAnimating) _float.repeat();
    if (!run) _float.stop();
    final raining = run && widget.condition.scene == WeatherCondition.rain;
    if (raining && !_rain.isAnimating) _rain.repeat();
    if (!raining) _rain.stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _entry.dispose();
    _float.dispose();
    _rain.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = _curved;
    final raining = widget.condition.scene == WeatherCondition.rain;
    return RepaintBoundary(
      child: SizedBox(
        height: HeroScene.height,
        child: FadeTransition(
          opacity: curved,
          child: Stack(
            alignment: Alignment.center,
            // The PNG has transparent padding that may overhang the box.
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(painter: _RingPainter()),
                ),
              ),
              AnimatedBuilder(
                animation: Listenable.merge([curved, _float]),
                // OverflowBox keeps the image at full size even though the
                // stage is shorter than the PNG's transparent padding.
                child: OverflowBox(
                  maxWidth: HeroScene.imageSize,
                  maxHeight: HeroScene.imageSize,
                  child: HeroImage(
                    condition: widget.condition,
                    size: HeroScene.imageSize,
                  ),
                ),
                builder: (context, child) {
                  final entry = 12 * (1 - curved.value);
                  final bob = math.sin(_float.value * 2 * math.pi) *
                      Tokens.floatAmplitude;
                  return Transform.translate(
                    offset: Offset(0, entry + bob),
                    child: child,
                  );
                },
              ),
              if (raining)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: ClipRect(
                        child: CustomPaint(painter: _RainPainter(_rain)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width * 0.92;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 + 14),
      width: w,
      height: w * 0.46,
    );
    canvas.drawOval(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Tokens.border.withOpacity(0.75),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => false;
}

/// Small translucent drops, repainted by [progress] only (no widget rebuilds).
class _RainPainter extends CustomPainter {
  _RainPainter(this.progress) : super(repaint: progress);
  final Animation<double> progress;

  static const _count = 26;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Tokens.accent.withOpacity(0.35)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final rng = math.Random(7);
    for (var i = 0; i < _count; i++) {
      final x0 = rng.nextDouble();
      // Whole cycles per loop keep the animation seamless.
      final speed = 1 + rng.nextInt(2);
      final phase = rng.nextDouble();
      final t = (progress.value * speed + phase) % 1.0;
      final y = t * (size.height + 20) - 10;
      final x = x0 * size.width - t * 10;
      canvas.drawLine(Offset(x, y), Offset(x - 3, y + 11), paint);
    }
  }

  @override
  bool shouldRepaint(_RainPainter old) => false;
}
