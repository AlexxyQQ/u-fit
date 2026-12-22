import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../extensions/workout_text.dart';

class LiveTime extends StatelessWidget {
  const LiveTime({
    required this.seconds,
    required this.size,
    required this.paused,
    super.key,
  });

  final int seconds;
  final double size;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final text = WorkoutText.clock(seconds: seconds);
    return Semantics(
      identifier: 'live_workout_time',
      container: true,
      label: LocaleKeys.features_exercise_live_elapsed.tr(),
      value: text,
      child: ExcludeSemantics(
        child: Opacity(
          opacity: paused ? 0.5 : 1,
          child: Text(
            text,
            key: const Key('live_workout_time'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontSize: size,
              letterSpacing: 0,
              height: 1,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}
