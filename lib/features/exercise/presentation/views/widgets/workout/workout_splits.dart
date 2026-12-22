import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/workout_cubit.dart';
import 'filled_glyph.dart';
import 'workout_split_row.dart';

class WorkoutSplits extends StatelessWidget {
  const WorkoutSplits({required this.state, super.key});

  static const double starSize = 14;

  final WorkoutState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final splits = state.splits;
    if (splits.isEmpty) {
      return const SizedBox.shrink();
    }
    final slowest = state.slowest;
    return Semantics(
      key: const Key('workout_splits'),
      identifier: 'workout_splits',
      container: true,
      label: state.splitsLabel,
      child: Card(
        margin: EdgeInsets.zero,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(
                      LocaleKeys.features_exercise_summary_splits.tr(),
                      style: theme.textTheme.titleSmall,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        FilledGlyph(
                          glyph: Glyphs.star,
                          color: scheme.primary,
                          size: starSize,
                        ),
                        Text(
                          LocaleKeys.features_exercise_summary_fastest.tr(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                for (final (index, seconds) in splits.indexed)
                  WorkoutSplitRow(
                    index: index,
                    seconds: seconds,
                    share: slowest == 0 ? 0 : seconds / slowest,
                    best: index == state.fastestIndex,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
