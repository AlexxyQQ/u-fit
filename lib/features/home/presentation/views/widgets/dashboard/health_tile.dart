import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../../../app/router/app_router.gr.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../health/presentation/enums/health_metric.dart';

class HealthTile extends StatelessWidget {
  const HealthTile({
    required this.identifier,
    required this.name,
    required this.value,
    required this.tint,
    required this.metric,
    this.detail,
    this.art,
    this.ring,
    this.hero = false,
    this.previewTag,
    this.pinArt = false,
    super.key,
  });

  final String identifier;

  final HealthMetric metric;
  final String name;
  final String value;
  final Color tint;
  final String? detail;
  final Widget? art;
  final Widget? ring;
  final bool hero;

  /// The label of the small "Preview" tag for estimated readings.
  final String? previewTag;

  /// Sits the art at the foot of a tile that a neighbour makes taller.
  final bool pinArt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final detail = this.detail;
    final art = this.art;
    final ring = this.ring;
    final previewTag = this.previewTag;
    final small = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      side: BorderSide(color: tint.withValues(alpha: 0.32)),
    );
    return Semantics(
      identifier: identifier,
      button: true,
      child: Tactile(
        child: Material(
          key: Key(identifier),
          color: scheme.surfaceContainer,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topRight,
                colors: [
                  tint.withValues(alpha: 0.22),
                  tint.withValues(alpha: 0),
                ],
                stops: const [0, 0.7],
                transform: const _EllipseTransform(),
              ),
            ),
            child: InkWell(
              onTap: () => unawaited(
                context.router.push(HealthRoute(metric: metric.name)),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: hero ? 112 : 0),
                child: Stack(
                  fit: StackFit.passthrough,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: hero
                            ? MainAxisAlignment.center
                            : MainAxisAlignment.start,
                        mainAxisSize: pinArt
                            ? MainAxisSize.max
                            : MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            spacing: AppSpacing.xs,
                            children: [
                              Flexible(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: 6,
                                  children: [
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: tint,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const SizedBox.square(
                                        dimension: 7,
                                      ),
                                    ),
                                    Flexible(
                                      child: Text(
                                        name,
                                        style: small?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          fontVariations: const [
                                            FontVariation('wght', 700),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (previewTag != null)
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                    border: Border.all(
                                      color: scheme.outlineVariant,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 2,
                                    ),
                                    child: Text(
                                      previewTag,
                                      style: small?.copyWith(
                                        fontSize: 9,
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              value,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontSize: hero ? 36 : 21,
                                height: 1.15,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          if (detail != null) Text(detail, style: small),
                          if (art != null)
                            if (pinArt)
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [art],
                                ),
                              )
                            else
                              art,
                        ],
                      ),
                    ),
                    if (ring != null)
                      Positioned(top: 12, right: 16, child: ring),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// CSS `radial-gradient(120% 100% at 100% 0, ...)`: an ellipse 1.2 widths
/// across and one height down from the top-right corner.
class _EllipseTransform extends GradientTransform {
  const _EllipseTransform();

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    final side = bounds.shortestSide;
    final corner = bounds.topRight;
    return Matrix4.translationValues(corner.dx, corner.dy, 0)
      ..scaleByDouble(1.2 * bounds.width / side, bounds.height / side, 1, 1)
      ..translateByDouble(-corner.dx, -corner.dy, 0, 1);
  }
}

/// A goal ring at the CSS geometry: circle radius 18 and stroke 5 on a
/// 44 unit box, drawn in [size] with the rounded whole-percent progress.
class GoalRing extends StatelessWidget {
  const GoalRing({
    required this.progress,
    required this.color,
    required this.size,
    super.key,
  });

  final double progress;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final stroke = size * 5 / 44;
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: ActivityRing(
          progress: (progress * 100).round().clamp(0, 100) / 100,
          color: color,
          size: size * 41 / 44,
          stroke: stroke,
        ),
      ),
    );
  }
}

/// One thin fill bar (blood oxygen, stress); two fills stack as the pressure pair.
class MetricMeter extends StatelessWidget {
  const MetricMeter({required this.fills, required this.color, super.key});

  /// Each fill is a share from 0 to 1, drawn top to bottom.
  final List<double> fills;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pair = fills.length > 1;
    final colors = [color, scheme.secondary];
    return ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 3,
        children: [
          for (final (index, fill) in fills.indexed)
            DecoratedBox(
              decoration: BoxDecoration(
                color: pair ? null : scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: SizedBox(
                  height: pair ? 3 : 6,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: fill.clamp(0.0, 1.0),
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: colors[index]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
