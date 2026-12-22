import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';

class LiveButtonPair extends StatelessWidget {
  const LiveButtonPair({
    required this.pauseLabel,
    required this.busy,
    required this.onFinish,
    required this.onPause,
    super.key,
  });

  static const double height = 46;

  final String pauseLabel;
  final bool busy;
  final VoidCallback onFinish;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      Expanded(
        child: Semantics(
          identifier: 'live_workout_finish_button',
          child: Tactile(
            enabled: !busy,
            child: OutlinedButton(
              key: const Key('live_workout_finish_button'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, height),
              ),
              onPressed: busy ? null : onFinish,
              child: Text(
                LocaleKeys.features_exercise_live_finish.tr(),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: RaisedButton(
          identifier: 'live_workout_pause_button',
          label: pauseLabel,
          onPressed: () {
            FeedbackScope.cue(context, cue: FeedbackCue.detent);
            onPause();
          },
        ),
      ),
    ],
  );
}
