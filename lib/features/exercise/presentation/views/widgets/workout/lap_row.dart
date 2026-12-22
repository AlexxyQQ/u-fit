import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import 'lap_button.dart';

class LapRow extends StatelessWidget {
  const LapRow({required this.laps, required this.onChanged, super.key});

  final int laps;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        LapButton(
          identifier: 'live_workout_lap_remove',
          label: LocaleKeys.features_exercise_live_removeLap.tr(),
          icon: Icons.remove_rounded,
          onPressed: () => onChanged(-1),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              identifier: 'live_workout_laps',
              liveRegion: true,
              child: Text(
                '$laps',
                key: const Key('live_workout_laps'),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 30,
                  letterSpacing: 0,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            Text(
              LocaleKeys.features_exercise_live_laps.tr(),
              style: theme.textTheme.labelMedium?.copyWith(
                fontSize: 11.5,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        LapButton(
          identifier: 'live_workout_lap_add',
          label: LocaleKeys.features_exercise_live_addLap.tr(),
          icon: Icons.add_rounded,
          onPressed: () => onChanged(1),
        ),
      ],
    );
  }
}
