import 'package:flutter/material.dart';

import '../../../../../../core/presentation/design/app_radius.dart';

class LiveStateChip extends StatelessWidget {
  const LiveStateChip({required this.label, required this.paused, super.key});

  static const double dot = 7;

  final String label;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = paused ? scheme.onSurfaceVariant : scheme.tertiary;
    return Semantics(
      identifier: 'live_workout_state',
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        key: const Key('live_workout_state'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              ExcludeSemantics(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: paused ? null : color,
                    shape: BoxShape.circle,
                    border: paused ? Border.all(color: color) : null,
                  ),
                  child: const SizedBox.square(dimension: dot),
                ),
              ),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
