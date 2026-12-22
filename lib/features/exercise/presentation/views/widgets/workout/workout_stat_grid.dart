import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../models/workout_stat.dart';
import 'workout_stat_value.dart';

class WorkoutStatGrid extends StatelessWidget {
  const WorkoutStatGrid({
    required this.items,
    required this.valueSize,
    this.splitUnit = false,
    super.key,
  });

  static const int columns = 2;

  final List<WorkoutStat> items;
  final double valueSize;
  final bool splitUnit;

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
                  child: Semantics(
                    key: Key(item.identifier),
                    identifier: item.identifier,
                    container: true,
                    child: MergeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                          child: Row(
                            spacing: 10,
                            children: [
                              IconBadge(
                                glyph: item.glyph,
                                tint: item.tint.color(scheme),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    WorkoutStatValue(
                                      value: item.value,
                                      size: valueSize,
                                      splitUnit: splitUnit,
                                    ),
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
                ),
            ],
          ),
      ],
    );
  }
}
