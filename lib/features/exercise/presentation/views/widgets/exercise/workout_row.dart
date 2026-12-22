import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/enums/distance_unit.dart';
import '../../../enums/sport_kind_content.dart';
import '../../../extensions/workout_text.dart';

class WorkoutRow extends StatelessWidget {
  const WorkoutRow({
    required this.workout,
    required this.unit,
    required this.now,
    required this.onTap,
    super.key,
  });

  final Workout workout;
  final DistanceUnit unit;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final identifier = 'exercise_workout_${workout.id}';
    final detailStyle = theme.textTheme.bodySmall?.copyWith(
      fontSize: 11.5,
      height: 1.45,
      color: scheme.onSurfaceVariant,
    );
    return Semantics(
      identifier: identifier,
      button: true,
      child: InkWell(
        key: Key(identifier),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        workout.sport.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      Text(
                        WorkoutText.when(
                          at: workout.startedAt,
                          now: now,
                          locale: locale,
                        ),
                        style: detailStyle,
                      ),
                      Text(
                        WorkoutText.line(w: workout, unit: unit),
                        style: detailStyle?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
