import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/design/map_colors.dart';
import '../../../../domain/entities/route_point.dart';
import 'route_map_painter.dart';

class RouteMap extends StatelessWidget {
  const RouteMap({
    required this.identifier,
    required this.points,
    required this.fit,
    required this.showHead,
    this.locating = false,
    this.caption = false,
    super.key,
  });

  final String identifier;
  final List<RoutePoint> points;
  final BoxFit fit;
  final bool showHead;
  final bool locating;
  final bool caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      identifier: identifier,
      image: true,
      label: LocaleKeys.features_exercise_live_mapLabel.tr(),
      child: ExcludeSemantics(
        child: Stack(
          key: Key(identifier),
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: RouteMapPainter(
                points: points,
                fit: fit,
                showHead: showHead,
                line: theme.colorScheme.primary,
              ),
            ),
            if (caption && (locating || points.length < 2))
              Center(
                child: Text(
                  LocaleKeys.features_exercise_live_locating.tr(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: MapColors.start,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
