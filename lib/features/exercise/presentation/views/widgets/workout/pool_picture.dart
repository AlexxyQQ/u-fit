import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/workout_cubit.dart';
import 'pool_painter.dart';

class PoolPicture extends StatelessWidget {
  const PoolPicture({required this.state, super.key});

  static const double aspect = 300 / 120;

  final WorkoutState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      image: true,
      label: state.poolLabel,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: aspect,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: PoolPainter(
                    water: Color.alphaBlend(
                      scheme.secondary.withValues(alpha: 0.22),
                      scheme.surfaceContainer,
                    ),
                    lane: scheme.secondary.withValues(alpha: 0.55),
                    swimmer: scheme.primary,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${state.workout?.laps ?? 0}',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontSize: 40,
                          letterSpacing: 0,
                          height: 1.1,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        state.lapsLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
