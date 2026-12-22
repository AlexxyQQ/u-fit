import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/workout_cubit.dart';
import 'strava_button.dart';

class WorkoutSaveActions extends StatelessWidget {
  const WorkoutSaveActions({
    required this.state,
    required this.onSave,
    required this.onStrava,
    super.key,
  });

  static const double height = 46;

  final WorkoutState state;
  final VoidCallback onSave;
  final VoidCallback onStrava;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: state.saved
              ? Semantics(
                  identifier: 'workout_save_button',
                  button: true,
                  child: OutlinedButton(
                    key: const Key('workout_save_button'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, height),
                      backgroundColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      disabledForegroundColor: scheme.tertiary,
                      side: BorderSide(
                        color: scheme.tertiary.withValues(alpha: 0.45),
                      ),
                    ),
                    onPressed: null,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        GlyphIcon(
                          glyph: Glyphs.check,
                          size: 18,
                          color: scheme.tertiary,
                        ),
                        Flexible(
                          child: Text(
                            LocaleKeys.features_exercise_summary_saved.tr(),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : RaisedButton(
                  identifier: 'workout_save_button',
                  label: LocaleKeys.features_exercise_summary_save.tr(),
                  onPressed: state.saving ? null : onSave,
                ),
        ),
        Expanded(
          child: StravaButton(
            shared: state.shared,
            onPressed: state.saving ? null : onStrava,
          ),
        ),
      ],
    );
  }
}
