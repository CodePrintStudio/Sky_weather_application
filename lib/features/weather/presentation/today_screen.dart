import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/weather_icon.dart';
import '../models/weather_condition.dart';
import '../models/weather_models.dart';
import '../state/weather_controller.dart';
import 'widgets/app_header.dart';
import 'widgets/hero_scene.dart';
import 'widgets/section_title.dart';

/// Today tab: current conditions, hero, hourly strip and atmosphere cards.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.onSearch});

  final VoidCallback onSearch;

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
            onSearch: onSearch,
          ),
          const SizedBox(height: 24),
          _CurrentBlock(w),
          // Hidden demo shortcut for screen recording: double-tap the hero to
          // step through sunny, cloudy, storm and night.
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onDoubleTap: () {
              final i = kScenes.indexOf(w.condition.scene);
              controller.setScene(kScenes[(i + 1) % kScenes.length]);
            },
            child: HeroScene(condition: w.condition),
          ),
          const _HeroHint(),
          const SizedBox(height: 24),
          SectionTitle(
            'Hourly forecast',
            trailing: Text('Next 24h  ›',
                style: AppText.ui(15, color: Tokens.accent)),
          ),
          const SizedBox(height: 12),
          _HourlyStrip(w.hourly),
          const SizedBox(height: 24),
          const SectionTitle('Atmosphere'),
          const SizedBox(height: 12),
          _Atmosphere(w),
          const SizedBox(height: 24),
          _DemoPreview(
            selected: controller.scene,
            onSelect: controller.setScene,
          ),
        ],
      ),
    );
  }
}

class _CurrentBlock extends StatelessWidget {
  const _CurrentBlock(this.w);
  final WeatherSnapshot w;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '${w.temperature} degrees Celsius, ${w.label}. '
          'Feels like ${w.feelsLike} degrees. High ${w.high}, low ${w.low}.',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      temperatureLabel(w.temperature),
                      style: AppText.display(76).copyWith(height: 1.05),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 150),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('NOW',
                            style: AppText.ui(15,
                                color: Tokens.accent,
                                weight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text(
                          highLowLabel(w.high, w.low),
                          textAlign: TextAlign.end,
                          style: AppText.ui(15, color: Tokens.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(w.label, style: AppText.display(24)),
            const SizedBox(height: 4),
            Text('Feels like ${temperatureLabel(w.feelsLike)}',
                style: AppText.ui(15, color: Tokens.muted)),
          ],
        ),
      ),
    );
  }
}

/// Hint label under the hero. The hero is a static PNG; no 3D orbit yet.
class _HeroHint extends StatelessWidget {
  const _HeroHint();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Tokens.border),
        ),
        child: Text(
          '3D WEATHER VIEW',
          style: AppText.ui(13,
              color: Tokens.text, weight: FontWeight.w700, letterSpacing: 0.4),
        ),
      ),
    );
  }
}

class _HourlyStrip extends StatelessWidget {
  const _HourlyStrip(this.hours);
  final List<HourlyForecast> hours;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 26,
      padding: const EdgeInsets.all(8),
      child: LayoutBuilder(
        builder: (context, box) {
          // Five cells fill the card; larger text widens cells and scrolls.
          final scale = MediaQuery.textScalerOf(context).scale(1);
          final cell = (box.maxWidth / 5).clamp(64.0 * scale.clamp(1, 1.6), 400);
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < hours.length; i++)
                  _HourCell(hours[i], width: cell.toDouble(), selected: i == 0),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HourCell extends StatelessWidget {
  const _HourCell(this.hour, {required this.width, required this.selected});

  final HourlyForecast hour;
  final double width;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '${hour.time}, ${hour.temperature} degrees, '
          '${hour.condition.description}',
      excludeSemantics: true,
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF244F6A) : null,
          borderRadius: BorderRadius.circular(Tokens.radiusMetric + 4),
          border: selected
              ? Border.all(color: Tokens.accent.withOpacity(0.55))
              : null,
        ),
        child: Column(
          children: [
            Text(
              hour.time,
              maxLines: 1,
              style: AppText.ui(
                14,
                color: selected ? Tokens.accent : Tokens.muted,
                weight: selected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
            const SizedBox(height: 8),
            WeatherIcon(hour.condition, size: 32),
            const SizedBox(height: 8),
            Text(temperatureLabel(hour.temperature),
                style: AppText.display(22)),
          ],
        ),
      ),
    );
  }
}

class _Atmosphere extends StatelessWidget {
  const _Atmosphere(this.w);
  final WeatherSnapshot w;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _MetricCard('Humidity', '${w.humidity}%', humidityNote(w.humidity)),
      _MetricCard('Wind', '${w.windKmh} km/h', windNote(w.windKmh)),
      _MetricCard('UV index', '${w.uv}', uvNote(w.uv)),
    ];
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    if (large) {
      return Column(
        children: [
          for (final c in cards)
            Padding(padding: const EdgeInsets.only(bottom: 10), child: c),
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: cards[i]),
          ],
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(this.label, this.value, this.note);
  final String label;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$label $value, $note',
      excludeSemantics: true,
      child: GlassCard(
        radius: Tokens.radiusCard,
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _fit(Text(label, style: AppText.ui(14, color: Tokens.muted))),
            const SizedBox(height: 6),
            _fit(Text(value, style: AppText.display(26))),
            const SizedBox(height: 6),
            _fit(Text(note, style: AppText.ui(13, color: Tokens.muted))),
          ],
        ),
      ),
    );
  }

  Widget _fit(Widget child) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: child,
      );
}

/// Clearly marked demo controls that switch the preview condition.
class _DemoPreview extends StatelessWidget {
  const _DemoPreview({required this.selected, required this.onSelect});

  final WeatherCondition selected;
  final ValueChanged<WeatherCondition> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DemoNote('DEMO PREVIEW  •  SAMPLE DATA'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in kScenes)
              _PreviewChip(
                label: c.previewLabel,
                selected: c == selected.scene,
                onTap: () => onSelect(c),
              ),
          ],
        ),
      ],
    );
  }
}

class _PreviewChip extends StatelessWidget {
  const _PreviewChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Preview $label',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF244F6A) : Tokens.surface,
              borderRadius: BorderRadius.circular(Tokens.radiusChip),
              border: Border.all(
                color: selected ? Tokens.accent : Tokens.border,
              ),
            ),
            child: Text(
              label,
              style: AppText.ui(14,
                  color: selected ? Tokens.accent : Tokens.text,
                  weight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
