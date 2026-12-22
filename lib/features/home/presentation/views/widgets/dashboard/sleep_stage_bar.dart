import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class SleepStageBar extends StatelessWidget {
  const SleepStageBar({required this.stages, super.key});

  final List<(String, int, Color)> stages;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              // growX 0.8s after a 0.3s delay, in 10 steps, from the left.
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: AppMotion.reduced(context) ? 1 : 0, end: 1),
                duration: const Duration(milliseconds: 1100),
                curve: const Interval(
                  0.3 / 1.1,
                  1,
                  curve: StepCurve(steps: 10),
                ),
                builder: (context, grow, _) => SizedBox(
                  height: 12,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (_, minutes, color) in stages)
                        if (minutes > 0)
                          Expanded(
                            flex: minutes,
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: grow,
                              child: ColoredBox(color: color),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (label, _, color) in stages)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xs,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: const SizedBox.square(dimension: 8),
                  ),
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
