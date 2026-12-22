import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class ReportStatGrid extends StatelessWidget {
  const ReportStatGrid({
    required this.items,
    required this.background,
    this.valueSize = 13,
    super.key,
  });

  static const int columns = 2;

  final List<StatItem> items;
  final Color background;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        for (var start = 0; start < items.length; start += columns)
          Row(
            spacing: AppSpacing.sm,
            children: [
              for (final item in items.skip(start).take(columns))
                Expanded(
                  child: MergeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          spacing: 10,
                          children: [
                            IconBadge(
                              icon: item.icon,
                              glyph: item.glyph,
                              tint: item.tint,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.value,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontSize: valueSize,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  if (item.label.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        item.label,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              fontSize: 11.5,
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                ],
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
      ],
    );
  }
}
