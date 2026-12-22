import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class SetupDone extends StatelessWidget {
  const SetupDone({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      liveRegion: true,
      child: Column(
        key: const Key('onboarding_done'),
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.lg,
        children: [
          const ExcludeSemantics(child: HourStrike()),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ],
      ),
    ),
  );
}
