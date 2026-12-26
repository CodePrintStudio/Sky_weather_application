import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/tokens.dart';

/// Wordmark, city, country and local time with a search shortcut.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.city,
    required this.country,
    required this.localTime,
    required this.onSearch,
  });

  final String city;
  final String country;
  final String localTime;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SKYSCAPE',
                  style: AppText.ui(14,
                      color: Tokens.accent,
                      weight: FontWeight.w700,
                      letterSpacing: 0.4),
                ),
                const SizedBox(height: 4),
                Semantics(
                  header: true,
                  child: Text(city, style: AppText.display(25)),
                ),
                const SizedBox(height: 4),
                Text(
                  '$country  •  Local time $localTime',
                  style: AppText.ui(14, color: Tokens.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            button: true,
            label: 'Search for a city',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSearch,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Tokens.surface.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(Tokens.radiusChip + 2),
                  border: Border.all(color: Tokens.border),
                ),
                child: const Icon(Icons.search_rounded,
                    color: Tokens.text, size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
