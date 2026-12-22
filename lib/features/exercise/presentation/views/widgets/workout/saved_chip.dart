import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';

class SavedChip extends StatelessWidget {
  const SavedChip({required this.saved, super.key});

  static const double glyphSize = 14;

  final bool saved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = saved ? scheme.tertiary : scheme.primary;
    return Semantics(
      identifier: 'workout_saved_chip',
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        key: const Key('workout_saved_chip'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: color.withValues(alpha: saved ? 0.45 : 0.5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              GlyphIcon(
                glyph: saved ? Glyphs.check : Glyphs.file,
                size: glyphSize,
                color: color,
              ),
              Text(
                saved
                    ? LocaleKeys.features_exercise_summary_saved.tr()
                    : LocaleKeys.features_exercise_summary_notSaved.tr(),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
