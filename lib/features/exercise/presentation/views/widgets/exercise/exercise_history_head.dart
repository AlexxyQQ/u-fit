import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../enums/workout_sort.dart';
import 'workout_sort_chips.dart';

class ExerciseHistoryHead extends StatelessWidget {
  const ExerciseHistoryHead({
    required this.totalsText,
    required this.showTotals,
    required this.sort,
    required this.onSortPicked,
    super.key,
  });

  final String totalsText;
  final bool showTotals;
  final WorkoutSort sort;
  final ValueChanged<WorkoutSort> onSortPicked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Semantics(
          header: true,
          child: Text(
            LocaleKeys.features_exercise_history_title.tr(),
            style: theme.textTheme.titleSmall,
          ),
        ),
        if (showTotals)
          Semantics(
            identifier: 'exercise_total',
            child: Text(
              totalsText,
              key: const Key('exercise_total'),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                height: 1.45,
                color: theme.colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: WorkoutSortChips(selected: sort, onSelected: onSortPicked),
        ),
      ],
    );
  }
}
