import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../extensions/workout_text.dart';
import 'filled_glyph.dart';

class WorkoutSplitRow extends StatelessWidget {
  const WorkoutSplitRow({
    required this.index,
    required this.seconds,
    required this.share,
    required this.best,
    super.key,
  });

  static const double indexWidth = 20;
  static const double timeWidth = 64;
  static const double barHeight = 8;
  static const double starSize = 14;

  final int index;
  final int seconds;
  final double share;
  final bool best;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scaler = MediaQuery.textScalerOf(context);
    final small = theme.textTheme.labelMedium?.copyWith(
      fontSize: 11.5,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      spacing: AppSpacing.sm,
      children: [
        SizedBox(
          width: scaler.scale(indexWidth),
          child: Text('${index + 1}', style: small),
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: share.clamp(0.0, 1.0),
              child: SizedBox(
                height: barHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: best
                        ? scheme.primary
                        : scheme.primary.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: scaler.scale(timeWidth),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: 4,
            children: [
              if (best)
                FilledGlyph(
                  glyph: Glyphs.star,
                  color: scheme.primary,
                  size: starSize,
                ),
              Text(
                WorkoutText.clock(seconds: seconds),
                style: small?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
