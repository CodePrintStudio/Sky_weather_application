import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../features/weather/models/weather_condition.dart';
import '../theme/tokens.dart';

/// Vector weather icon drawn with a [CustomPainter] (no assets).
class WeatherIcon extends StatelessWidget {
  const WeatherIcon(this.condition, {super.key, this.size = 28});

  final WeatherCondition condition;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Decorative: the surrounding widget supplies the spoken label.
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _IconPainter(condition)),
      ),
    );
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.condition);
  final WeatherCondition condition;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    switch (condition) {
      case WeatherCondition.sunny:
        _sun(canvas, Offset(s / 2, s / 2), s * 0.2, s * 0.42);
      case WeatherCondition.partly:
        _sun(canvas, Offset(s * 0.36, s * 0.38), s * 0.17, s * 0.36);
        _cloud(canvas, s, dx: s * 0.1, dy: s * 0.18);
      case WeatherCondition.cloudy:
        _cloud(canvas, s, dy: s * 0.0);
      case WeatherCondition.rain:
        _cloud(canvas, s, dy: -s * 0.12);
        final p = Paint()
          ..color = Tokens.accent
          ..strokeWidth = s * 0.05
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 3; i++) {
          final x = s * (0.32 + i * 0.18);
          canvas.drawLine(Offset(x, s * 0.78), Offset(x - s * 0.05, s * 0.9), p);
        }
      case WeatherCondition.night:
        final r = s * 0.34;
        final c = Offset(s / 2, s / 2);
        final moon = Path()
          ..addOval(Rect.fromCircle(center: c, radius: r));
        final cut = Path()
          ..addOval(Rect.fromCircle(
              center: c.translate(r * 0.55, -r * 0.35), radius: r * 0.85));
        canvas.drawPath(
          Path.combine(PathOperation.difference, moon, cut),
          Paint()..color = Tokens.sun,
        );
    }
  }

  void _sun(Canvas canvas, Offset c, double r, double rayOuter) {
    canvas.drawCircle(c, r, Paint()..color = Tokens.sun);
    final ray = Paint()
      ..color = Tokens.sun
      ..strokeWidth = r * 0.28
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * (r * 1.45), c + d * (r * 1.45 + rayOuter * 0.28), ray);
    }
  }

  void _cloud(Canvas canvas, double s, {double dx = 0, double dy = 0}) {
    final p = Paint()..color = Tokens.cloud;
    final path = Path()
      ..addOval(Rect.fromCircle(center: Offset(s * 0.34 + dx, s * 0.62 + dy), radius: s * 0.18))
      ..addOval(Rect.fromCircle(center: Offset(s * 0.52 + dx, s * 0.5 + dy), radius: s * 0.22))
      ..addOval(Rect.fromCircle(center: Offset(s * 0.7 + dx, s * 0.62 + dy), radius: s * 0.17))
      ..addRRect(RRect.fromLTRBR(s * 0.3 + dx, s * 0.6 + dy, s * 0.74 + dx,
          s * 0.8 + dy, Radius.circular(s * 0.09)));
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.condition != condition;
}
