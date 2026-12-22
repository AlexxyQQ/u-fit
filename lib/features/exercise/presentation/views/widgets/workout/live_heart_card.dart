import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/live_workout_cubit.dart';
import '../../../enums/heart_zone_content.dart';
import 'zone_bar.dart';
import 'zone_chip.dart';

class LiveHeartCard extends StatelessWidget {
  const LiveHeartCard({required this.state, super.key});

  static const double glyphSize = 28;
  static const double mixShare = 0.28;

  final LiveWorkoutState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bpm = state.heartRate;
    final zone = state.zone;
    return Semantics(
      key: const Key('live_workout_heart_card'),
      identifier: 'live_workout_heart_card',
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
                spacing: 12,
                children: [
                  Expanded(
                    child: ExcludeSemantics(
                      child: Row(
                        spacing: 6,
                        children: [
                          Beat(
                            active: !state.paused,
                            child: GlyphIcon(
                              glyph: Glyphs.heart,
                              size: glyphSize,
                              color: Color.lerp(
                                TintColors.heart,
                                scheme.onSurface,
                                mixShare,
                              )!,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              bpm == null
                                  ? LocaleKeys.features_exercise_units_none.tr()
                                  : '$bpm',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontSize: 34,
                                letterSpacing: 0,
                                height: 1,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          Text(
                            LocaleKeys.features_exercise_units_bpm.tr(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Flexible(
                    child: ZoneChip(
                      identifier: 'live_workout_zone',
                      label: zone == null
                          ? LocaleKeys.features_exercise_live_connectWatch.tr()
                          : zone.title,
                      color: zone == null
                          ? scheme.onSurfaceVariant
                          : zone.color(scheme),
                    ),
                  ),
                ],
              ),
              ZoneBar(
                active: zone,
                dim: true,
                now: bpm == null ? null : state.zoneAt(bpm: bpm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
