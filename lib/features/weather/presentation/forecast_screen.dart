import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/weather_icon.dart';
import '../models/weather_models.dart';
import '../state/weather_controller.dart';
import 'widgets/app_header.dart';
import 'widgets/hero_image.dart';

/// Forecast tab: next-day summary and the seven-day list.
class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key, required this.active, required this.onSearch});

  /// True while this tab is visible. Replays the row stagger on entry.
  final bool active;
  final VoidCallback onSearch;

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen>
    with SingleTickerProviderStateMixin {
  static const _rowAnim = Duration(milliseconds: 300);
  static const _rows = 7;

  late final AnimationController _stagger = AnimationController(
    vsync: this,
    duration: _rowAnim + Tokens.stagger * (_rows - 1),
  );

  Object? _lastScene;
  bool _reduce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = MediaQuery.disableAnimationsOf(context);
    final scene = WeatherScope.of(context).snapshot?.condition;
    if (scene != _lastScene) {
      _lastScene = scene;
      _play();
    }
  }

  @override
  void didUpdateWidget(ForecastScreen old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _play();
  }

  void _play() {
    if (_reduce) {
      _stagger.value = 1;
    } else {
      _stagger.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _stagger.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = WeatherScope.of(context);
    final w = controller.snapshot;
    if (w == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppHeader(
            city: w.place.city,
            country: w.place.country,
            localTime: controller.localTime,
            onSearch: widget.onSearch,
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text('The week ahead', style: AppText.display(30)),
                ),
                const SizedBox(height: 6),
                Text(
                  'Seven-day forecast  •  ${w.isSample ? 'Illustrative data' : 'Live data'}',
                  style: AppText.ui(15, color: Tokens.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _TomorrowSummary(w.tomorrow),
          const SizedBox(height: 16),
          _WeeklyCard(days: w.weekly, animation: _stagger),
        ],
      ),
    );
  }
}

class _TomorrowSummary extends StatelessWidget {
  const _TomorrowSummary(this.tomorrow);
  final TomorrowOutlook tomorrow;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              container: true,
              label: 'Tomorrow ${tomorrow.temperature} degrees, ${tomorrow.label}',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tomorrow',
                      style: AppText.ui(17, color: Tokens.muted)),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(temperatureLabel(tomorrow.temperature),
                        style: AppText.display(58)),
                  ),
                  const SizedBox(height: 6),
                  Text(tomorrow.label, style: AppText.display(18)),
                ],
              ),
            ),
          ),
          HeroImage(condition: tomorrow.condition, size: 200),
        ],
      ),
    );
  }
}

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({required this.days, required this.animation});

  final List<DailyForecast> days;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final total = animation is AnimationController
        ? (animation as AnimationController).duration!.inMilliseconds
        : 600;
    return GlassCard(
      radius: 30,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < days.length; i++) ...[
            _StaggerItem(
              animation: animation,
              begin: i * Tokens.stagger.inMilliseconds / total,
              end: (i * Tokens.stagger.inMilliseconds + 300) / total,
              child: _DayRow(days[i]),
            ),
            if (i < days.length - 1)
              Divider(height: 1, color: Tokens.border.withOpacity(0.7)),
          ],
        ],
      ),
    );
  }
}

class _StaggerItem extends StatelessWidget {
  const _StaggerItem({
    required this.animation,
    required this.begin,
    required this.end,
    required this.child,
  });

  final Animation<double> animation;
  final double begin;
  final double end;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curved = animation.drive(CurveTween(
      curve: Interval(
        begin.clamp(0.0, 1.0).toDouble(),
        end.clamp(0.0, 1.0).toDouble(),
        curve: Tokens.curve,
      ),
    ));
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.25), end: Offset.zero)
            .animate(curved),
        child: child,
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow(this.day);
  final DailyForecast day;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '${day.day}, ${day.condition.description}, '
          'low ${day.low} degrees, high ${day.high} degrees',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(day.day,
                    style: AppText.ui(17, weight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 8),
            WeatherIcon(day.condition, size: 30),
            const SizedBox(width: 10),
            SizedBox(
              width: 38,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(temperatureLabel(day.low),
                    style: AppText.ui(17, color: Tokens.muted)),
              ),
            ),
            Expanded(child: _RangeBar(low: day.low, high: day.high)),
            const SizedBox(width: 10),
            SizedBox(
              width: 38,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(temperatureLabel(day.high),
                    style: AppText.ui(17, weight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RangeBar extends StatelessWidget {
  const _RangeBar({required this.low, required this.high});
  final int low;
  final int high;

  @override
  Widget build(BuildContext context) {
    final r = rangeFractions(low, high);
    final color = high >= 30 ? const Color(0xFFFFC272) : const Color(0xFF86D8E6);
    return SizedBox(
      height: 8,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          return Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2A3F55),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Positioned(
                left: w * r.start,
                width: w * (r.end - r.start),
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
