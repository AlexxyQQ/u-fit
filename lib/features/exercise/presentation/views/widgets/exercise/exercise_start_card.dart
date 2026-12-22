import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/enums/sport_kind.dart';
import 'sport_grid.dart';

class ExerciseStartCard extends StatelessWidget {
  const ExerciseStartCard({
    required this.sport,
    required this.noteText,
    required this.startLabel,
    required this.starting,
    required this.onSportPicked,
    required this.onStart,
    super.key,
  });

  final SportKind sport;
  final String noteText;
  final String startLabel;
  final bool starting;
  final ValueChanged<SportKind> onSportPicked;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final footNote = theme.textTheme.bodySmall?.copyWith(
      fontSize: 11.5,
      height: 1.45,
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Semantics(
      key: const Key('exercise_start_card'),
      identifier: 'exercise_start_card',
      container: true,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      LocaleKeys.features_exercise_start_title.tr(),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    LocaleKeys.features_exercise_start_subtitle.tr(),
                    style: footNote,
                  ),
                ],
              ),
              SportGrid(
                selected: sport,
                enabled: !starting,
                onSelected: onSportPicked,
              ),
              Text(noteText, style: footNote),
              RaisedButton(
                identifier: 'exercise_start_button',
                label: startLabel,
                onPressed: starting ? null : onStart,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
