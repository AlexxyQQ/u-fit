import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';

class ExerciseFailureView extends StatelessWidget {
  const ExerciseFailureView({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      StateView(
        identifier: 'exercise_failure',
        tone: StatusTone.error,
        title: LocaleKeys.features_exercise_history_loadFailed.tr(),
        message: message,
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        child: RaisedButton(
          identifier: 'exercise_retry_button',
          label: LocaleKeys.features_exercise_history_retry.tr(),
          onPressed: onRetry,
        ),
      ),
    ],
  );
}
