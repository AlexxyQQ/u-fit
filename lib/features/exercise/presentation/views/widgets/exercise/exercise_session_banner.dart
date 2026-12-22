import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';

class ExerciseSessionBanner extends StatelessWidget {
  const ExerciseSessionBanner({
    required this.title,
    required this.time,
    required this.onOpen,
    super.key,
  });

  final String title;
  final String time;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      key: const Key('exercise_session_banner'),
      identifier: 'exercise_session_banner',
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.1),
            scheme.surfaceContainer,
          ),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: Color.alphaBlend(
              scheme.primary.withValues(alpha: 0.42),
              scheme.outlineVariant,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      time,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        height: 1.45,
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                identifier: 'exercise_session_open_button',
                button: true,
                child: Tactile(
                  child: OutlinedButton(
                    key: const Key('exercise_session_open_button'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: const StadiumBorder(),
                      backgroundColor: scheme.surfaceContainer,
                      foregroundColor: scheme.onSurface,
                      side: BorderSide(color: scheme.outlineVariant),
                      textStyle: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: onOpen,
                    child: Text(LocaleKeys.features_exercise_session_open.tr()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
