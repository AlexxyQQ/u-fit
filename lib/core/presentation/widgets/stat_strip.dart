import 'package:flutter/material.dart';

import '../design/app_spacing.dart';
import 'icon_badge.dart';
import 'stat_item.dart';

class StatStrip extends StatelessWidget {
  const StatStrip({required this.items, this.columns = 2, super.key});

  final List<StatItem> items;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.md,
      children: [
        for (var start = 0; start < items.length; start += columns)
          Row(
            spacing: AppSpacing.sm,
            children: [
              for (var index = start; index < start + columns; index++)
                Expanded(
                  child: index >= items.length
                      ? const SizedBox.shrink()
                      : MergeSemantics(
                          child: Row(
                            spacing: 10,
                            children: [
                              IconBadge(
                                icon: items[index].icon,
                                glyph: items[index].glyph,
                                tint: items[index].tint,
                              ),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      items[index].value,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                    ),
                                    Text(
                                      items[index].label,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
            ],
          ),
      ],
    );
  }
}
