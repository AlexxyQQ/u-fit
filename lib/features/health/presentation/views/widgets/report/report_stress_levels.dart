import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../enums/stress_level.dart';

class ReportStressLevels extends StatelessWidget {
  const ReportStressLevels({required this.current, super.key});

  final StressLevel current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runSpacing: 4,
        children: [
          for (final level in StressLevel.values)
            DecoratedBox(
              key: Key('health_level_${level.name}'),
              decoration: BoxDecoration(
                color: level == current ? scheme.surfaceContainerHighest : null,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: level.color(scheme: scheme),
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(dimension: 8),
                    ),
                    Text(
                      level.label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: level == current
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: level == current
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    if (level == current)
                      GlyphIcon(
                        glyph: Glyphs.check,
                        size: 12,
                        color: scheme.onSurface,
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
