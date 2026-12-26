import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/weather_icon.dart';
import '../models/weather_models.dart';
import '../state/weather_controller.dart';
import 'widgets/hero_image.dart';
import 'widgets/section_title.dart';

/// Places tab: city search, current city and saved places (offline sample).
class PlacesScreen extends StatefulWidget {
  const PlacesScreen({
    super.key,
    required this.searchFocus,
    required this.onPlaceSelected,
  });

  final FocusNode searchFocus;

  /// Called after the user picks a city, so the shell can show Today.
  final VoidCallback onPlaceSelected;

  @override
  State<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<PlacesScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _select(WeatherController c, Place p) async {
    _text.clear();
    widget.searchFocus.unfocus();
    await c.selectPlace(p);
    widget.onPlaceSelected();
  }

  @override
  Widget build(BuildContext context) {
    final c = WeatherScope.of(context);
    final w = c.snapshot;
    if (w == null) return const SizedBox.shrink();
    final searching = c.query.trim().isNotEmpty;

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SKYSCAPE',
                    style: AppText.ui(14,
                        color: Tokens.accent,
                        weight: FontWeight.w700,
                        letterSpacing: 0.4)),
                const SizedBox(height: 10),
                Semantics(
                  header: true,
                  child: Text('Your places', style: AppText.display(34)),
                ),
                const SizedBox(height: 6),
                Text('Keep the skies you care about close.',
                    style: AppText.ui(15, color: Tokens.muted)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SearchField(controller: _text, focus: widget.searchFocus, state: c),
          const SizedBox(height: 24),
          if (searching)
            _Results(
              state: c,
              onSelect: (p) => _select(c, p),
            )
          else ...[
            const SectionTitle('Current location'),
            const SizedBox(height: 12),
            _CurrentCard(w),
            const SizedBox(height: 24),
            SectionTitle(
              'Saved places',
              trailing: Semantics(
                button: true,
                label: 'Add a place',
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.searchFocus.requestFocus,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text('+ Add',
                        style: AppText.ui(16,
                            color: Tokens.accent, weight: FontWeight.w700)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (c.savedPlaces.isEmpty)
              const _EmptyNote('No saved places yet. Search for a city to add one.')
            else
              for (final p in c.savedPlaces)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Dismissible(
                    key: ValueKey('saved-${p.city}-${p.country}'),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => c.toggleSaved(p),
                    background: const _RemoveBackground(),
                    child: _PlaceTile(
                      place: p,
                      onTap: () => _select(c, p),
                    ),
                  ),
                ),
          ],
          const SizedBox(height: 12),
          const DemoNote('DEMO LOCATIONS  •  OFFLINE SAMPLE DATA'),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'These cities and temperatures are bundled with the app. '
              'No location permission, account or network is used. '
              'Swipe a saved place left to remove it.',
              style: AppText.ui(13, color: Tokens.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focus,
    required this.state,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final WeatherController state;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 26,
      color: const Color(0xFF16314D).withOpacity(0.9),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: Tokens.accent, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focus,
              onChanged: state.setQuery,
              textInputAction: TextInputAction.search,
              cursorColor: Tokens.accent,
              style: AppText.ui(17),
              decoration: InputDecoration(
                hintText: 'Search for a city',
                hintStyle: AppText.ui(17, color: Tokens.muted),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
              ),
            ),
          ),
          if (state.query.isNotEmpty)
            IconButton(
              tooltip: 'Clear search',
              icon: const Icon(Icons.close_rounded, color: Tokens.muted),
              onPressed: () {
                controller.clear();
                state.setQuery('');
              },
            ),
        ],
      ),
    );
  }
}

class _CurrentCard extends StatelessWidget {
  const _CurrentCard(this.w);
  final WeatherSnapshot w;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '${w.place.city}, ${w.place.country}, ${w.temperature} degrees, '
          '${w.label}',
      excludeSemantics: true,
      child: GlassCard(
        radius: 30,
        padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(w.place.city, style: AppText.display(22)),
                  ),
                  const SizedBox(height: 4),
                  Text(w.place.country,
                      style: AppText.ui(15, color: Tokens.muted)),
                  const SizedBox(height: 14),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(temperatureLabel(w.temperature),
                        style: AppText.display(52)),
                  ),
                  const SizedBox(height: 14),
                  Text(w.label, style: AppText.ui(16, color: Tokens.muted)),
                ],
              ),
            ),
            HeroImage(condition: w.condition, size: 170),
          ],
        ),
      ),
    );
  }
}

class _PlaceTile extends StatelessWidget {
  const _PlaceTile({required this.place, required this.onTap, this.trailing});

  final Place place;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${place.city}, ${place.country}, ${place.temperature} degrees, '
          '${place.condition.description}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: GlassCard(
          radius: 28,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.city, style: AppText.display(22)),
                    const SizedBox(height: 4),
                    Text(place.country,
                        style: AppText.ui(15, color: Tokens.muted)),
                  ],
                ),
              ),
              WeatherIcon(place.condition, size: 36),
              const SizedBox(width: 18),
              Text(temperatureLabel(place.temperature),
                  style: AppText.display(32)),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.state, required this.onSelect});

  final WeatherController state;
  final ValueChanged<Place> onSelect;

  @override
  Widget build(BuildContext context) {
    final results = state.searchResults;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Results'),
        const SizedBox(height: 12),
        if (results.isEmpty)
          _EmptyNote('No sample city matches "${state.query.trim()}".')
        else
          for (final p in results)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PlaceTile(
                place: p,
                onTap: () => onSelect(p),
                trailing: IconButton(
                  tooltip: state.isSaved(p) ? 'Remove from saved' : 'Save place',
                  onPressed: () => state.toggleSaved(p),
                  icon: Icon(
                    state.isSaved(p)
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: Tokens.accent,
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => GlassCard(
        radius: Tokens.radiusCard,
        padding: const EdgeInsets.all(18),
        child: Text(text, style: AppText.ui(15, color: Tokens.muted)),
      );
}

class _RemoveBackground extends StatelessWidget {
  const _RemoveBackground();

  @override
  Widget build(BuildContext context) => Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: const Color(0xFF5A2A3A),
          borderRadius: BorderRadius.circular(28),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Tokens.text),
      );
}
