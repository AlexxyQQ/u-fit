import 'package:flutter/material.dart';

import '../../../../../../core/presentation/design/app_motion.dart';
import '../../../../../../core/presentation/design/app_radius.dart';
import '../../../../../../core/presentation/design/enums/heart_zone.dart';
import 'zone_marker.dart';

class ZoneBar extends StatelessWidget {
  const ZoneBar({
    this.active,
    this.dim = false,
    this.now,
    this.average,
    this.high,
    super.key,
  });

  static const double barHeight = 8;
  static const double labelGap = 5;
  static const double segmentGap = 3;

  final HeartZone? active;
  final bool dim;
  final double? now;
  final double? average;
  final double? high;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: segmentGap,
            children: [
              for (final zone in HeartZone.values)
                Expanded(
                  child: AnimatedOpacity(
                    opacity: !dim || zone == active ? 1 : 0.4,
                    duration: AppMotion.reduced(context)
                        ? Duration.zero
                        : AppMotion.base,
                    child: Column(
                      children: [
                        SizedBox(
                          height: barHeight,
                          width: double.infinity,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: zone.color(scheme),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: labelGap),
                        Text(
                          '${zone.index + 1}',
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
          if (average case final position?)
            ZoneMarker(position: position, size: 14, top: -3, ring: 2),
          if (high case final position?)
            ZoneMarker(
              position: position,
              size: 11,
              top: -2,
              ring: 2,
              diamond: true,
            ),
          if (now case final position?)
            ZoneMarker(position: position, size: 18, top: -5, ring: 3),
        ],
      ),
    );
  }
}
