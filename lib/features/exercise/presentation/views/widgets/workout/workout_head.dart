import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../home/presentation/views/widgets/home/page_head.dart';
import '../../../../domain/entities/workout.dart';
import '../../../enums/sport_kind_content.dart';
import '../../../extensions/workout_text.dart';
import 'saved_chip.dart';

class WorkoutHead extends StatelessWidget {
  const WorkoutHead({required this.workout, required this.title, super.key});

  static const double stackScale = 1.4;

  final Workout workout;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final large = MediaQuery.textScalerOf(context).scale(1) > stackScale;
    final chip = SavedChip(saved: workout.saved);
    final identity = Row(
      spacing: 10,
      children: [
        IconBadge(
          size: 44,
          iconSize: 24,
          tint: theme.colorScheme.primary,
          glyph: workout.sport.glyph,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHead(identifier: 'workout_title', title: title),
              Text(
                WorkoutText.when(
                  at: workout.startedAt,
                  now: DateTime.now(),
                  locale: Localizations.localeOf(context).toString(),
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontSize: 11.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (!large) chip,
      ],
    );
    if (!large) {
      return identity;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [identity, chip],
    );
  }
}
