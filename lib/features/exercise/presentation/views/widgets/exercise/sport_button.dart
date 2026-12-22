import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/enums/sport_kind.dart';
import '../../../enums/sport_kind_content.dart';

class SportButton extends StatelessWidget {
  const SportButton({
    required this.sport,
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    super.key,
  });

  final SportKind sport;
  final bool selected;
  final ValueChanged<SportKind> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.md);
    final label = selected
        ? LocaleKeys.features_exercise_selected.tr(
            namedArgs: {'name': sport.title},
          )
        : sport.title;
    return Semantics(
      identifier: sport.identifier,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Tactile(
          enabled: enabled,
          child: Material(
            key: Key(sport.identifier),
            color: selected
                ? Color.alphaBlend(
                    scheme.primary.withValues(alpha: 0.14),
                    scheme.surfaceContainer,
                  )
                : scheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: 1.5,
              ),
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: enabled
                  ? () {
                      FeedbackScope.cue(context, cue: FeedbackCue.detent);
                      onSelected(sport);
                    }
                  : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 68),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 10,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 6,
                    children: [
                      Notch(
                        active: selected,
                        child: GlyphIcon(
                          glyph: sport.glyph,
                          color: selected ? scheme.primary : scheme.onSurface,
                          size: 26,
                          stroke: 1.9,
                        ),
                      ),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          fontVariations: const [FontVariation('wght', 700)],
                          color: scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
