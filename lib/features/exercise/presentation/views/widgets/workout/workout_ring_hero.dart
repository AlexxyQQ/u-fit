import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../enums/workout_tint.dart';
import '../../../extensions/workout_text.dart';

class WorkoutRingHero extends StatelessWidget {
  const WorkoutRingHero({required this.seconds, super.key});

  static const double box = 148;
  static const double ringSize = 140.64;
  static const double ringStroke = 13.32;

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = WorkoutTint.time.color(scheme);
    final time = WorkoutText.clock(seconds: seconds);
    final label = LocaleKeys.features_exercise_stats_time.tr();
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: Semantics(
          image: true,
          label: '$time $label',
          child: ExcludeSemantics(
            child: SizedBox.square(
              dimension: box,
              child: Center(
                child: ActivityRing(
                  progress: 1,
                  color: tint,
                  size: ringSize,
                  stroke: ringStroke,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          GlyphIcon(
                            glyph: Glyphs.clock,
                            size: 18,
                            color: Color.lerp(tint, scheme.onSurface, 0.28)!,
                          ),
                          Text(
                            time,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 26,
                              letterSpacing: 0,
                              height: 1.2,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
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
        ),
      ),
    );
  }
}
