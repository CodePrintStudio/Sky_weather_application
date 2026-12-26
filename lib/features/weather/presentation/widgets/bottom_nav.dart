import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/tokens.dart';

/// Persistent Today / Forecast / Places navigation.
class BottomNav extends StatelessWidget {
  const BottomNav({super.key, required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const _items = [
    (Icons.home_outlined, 'Today'),
    (Icons.web_asset_outlined, 'Forecast'),
    (Icons.location_on_outlined, 'Places'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Tokens.background.withOpacity(0.92),
        borderRadius: BorderRadius.circular(Tokens.radiusNav + 4),
        border: Border.all(color: Tokens.border.withOpacity(0.9)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _items.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                label: _items[i].$2,
                excludeSemantics: true,
                child: InkResponse(
                  onTap: () => onChanged(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _items[i].$1,
                          size: 26,
                          color: i == index ? Tokens.accent : Tokens.muted,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _items[i].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.ui(
                            14,
                            color: i == index ? Tokens.accent : Tokens.muted,
                            weight:
                                i == index ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
