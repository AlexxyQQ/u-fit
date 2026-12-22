import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/workout_cubit.dart';
import '../../../enums/heart_zone_content.dart';
import 'workout_heart_key.dart';
import 'zone_bar.dart';
import 'zone_chip.dart';

class WorkoutHeartCard extends StatelessWidget {
  const WorkoutHeartCard({required this.state, super.key});

  static const double glyphSize = 22;
  static const double mixShare = 0.28;

  final WorkoutState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final workout = state.workout;
    final zone = state.zone;
    final average = workout?.heartAverage;
    final high = workout?.heartHigh;
    if (workout == null || zone == null || average == null || high == null) {
      return const SizedBox.shrink();
    }
    return Semantics(
      key: const Key('workout_heart_card'),
      identifier: 'workout_heart_card',
      container: true,
      label: state.heartLabel,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Expanded(
                    child: ExcludeSemantics(
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          GlyphIcon(
                            glyph: Glyphs.heart,
                            size: glyphSize,
                            color: Color.lerp(
                              TintColors.heart,
                              scheme.onSurface,
                              mixShare,
                            )!,
                          ),
                          WorkoutHeartKey(
                            value: average,
                            label: LocaleKeys.features_exercise_summary_avg
                                .tr(),
                          ),
                          WorkoutHeartKey(
                            value: high,
                            label: LocaleKeys.features_exercise_summary_max
                                .tr(),
                            diamond: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Flexible(
                    child: ZoneChip(
                      identifier: 'workout_zone',
                      label: zone.title,
                      color: zone.color(scheme),
                    ),
                  ),
                ],
              ),
              ZoneBar(
                average: state.zoneAt(bpm: average),
                high: state.zoneAt(bpm: high),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
