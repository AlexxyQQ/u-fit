import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import 'filled_glyph.dart';

class StravaButton extends StatelessWidget {
  const StravaButton({
    required this.shared,
    required this.onPressed,
    super.key,
  });

  static const String mark =
      'M8.2 2 3 13h4.1l2.2-4.7 2.2 4.7h4.1L9.8 2H8.2Zm6.1 8.1-4.2 9h4.1l2.3-4.8 2.2 4.8h4.1l-6.6-9h-1.9Z';
  static const double markSize = 18;
  static const double sharedOpacity = 0.82;

  final bool shared;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      identifier: 'workout_strava_button',
      button: true,
      child: Tactile(
        enabled: onPressed != null,
        child: Opacity(
          opacity: shared ? sharedOpacity : 1,
          child: FilledButton(
            key: const Key('workout_strava_button'),
            style: FilledButton.styleFrom(
              backgroundColor: TintColors.strava,
              foregroundColor: TintColors.stravaInk,
              disabledBackgroundColor: TintColors.strava,
              disabledForegroundColor: TintColors.stravaInk,
              minimumSize: const Size(0, 46),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              textStyle: theme.textTheme.labelMedium?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: shared ? null : onPressed,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                const FilledGlyph(
                  glyph: mark,
                  color: TintColors.stravaInk,
                  size: markSize,
                ),
                Flexible(
                  child: Text(
                    shared
                        ? LocaleKeys.features_exercise_summary_stravaSaved.tr()
                        : LocaleKeys.features_exercise_summary_strava.tr(),
                    textAlign: TextAlign.center,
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
