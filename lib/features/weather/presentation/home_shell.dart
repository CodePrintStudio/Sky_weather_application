import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../models/weather_condition.dart';
import '../state/weather_controller.dart';
import 'forecast_screen.dart';
import 'places_screen.dart';
import 'today_screen.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/sky_background.dart';

/// Scene background, the three tabs and the persistent navigation.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _tab = ValueNotifier<int>(0);
  final _searchFocus = FocusNode();
  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    // Warm the four hero PNGs so scene switches never flash.
    for (final c in kScenes) {
      precacheImage(AssetImage(c.heroAsset), context, onError: (_, __) {});
    }
  }

  @override
  void dispose() {
    _tab.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _openSearch() {
    _tab.value = 2;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = WeatherScope.of(context);
    final condition = c.snapshot?.condition ?? c.scene;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          SkyBackground(condition: condition),
          SafeArea(
            child: Column(
              children: [
                Expanded(child: _Body(c, _tab, _searchFocus, _openSearch)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
                  child: ValueListenableBuilder<int>(
                    valueListenable: _tab,
                    builder: (_, i, __) =>
                        BottomNav(index: i, onChanged: (v) => _tab.value = v),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.c, this.tab, this.searchFocus, this.onSearch);

  final WeatherController c;
  final ValueNotifier<int> tab;
  final FocusNode searchFocus;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    switch (c.status) {
      case LoadStatus.loading:
        return Center(
          child: Semantics(
            label: 'Loading weather',
            child: const CircularProgressIndicator(color: Tokens.accent),
          ),
        );
      case LoadStatus.error:
        return _ErrorView(onRetry: c.initialize);
      case LoadStatus.ready:
        return ValueListenableBuilder<int>(
          valueListenable: tab,
          builder: (_, i, __) => IndexedStack(
            index: i,
            children: [
              // TickerMode pauses hidden tabs' animations.
              TickerMode(
                enabled: i == 0,
                child: TodayScreen(onSearch: onSearch),
              ),
              TickerMode(
                enabled: i == 1,
                child: ForecastScreen(active: i == 1, onSearch: onSearch),
              ),
              TickerMode(
                enabled: i == 2,
                child: PlacesScreen(
                  searchFocus: searchFocus,
                  onPlaceSelected: () => tab.value = 0,
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 48, color: Tokens.muted),
            const SizedBox(height: 16),
            Text('Weather unavailable',
                textAlign: TextAlign.center, style: AppText.display(22)),
            const SizedBox(height: 8),
            Text(
              'The sample data could not be loaded. Check the app assets and try again.',
              textAlign: TextAlign.center,
              style: AppText.ui(15, color: Tokens.muted),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: Tokens.accent,
                foregroundColor: Tokens.background,
                minimumSize: const Size(120, 48),
              ),
              child: Text('Retry',
                  style: AppText.ui(16,
                      color: Tokens.background, weight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}
