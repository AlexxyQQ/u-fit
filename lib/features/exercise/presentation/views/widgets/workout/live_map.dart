import 'package:flutter/material.dart';

import '../../../../../../core/presentation/design/app_radius.dart';
import '../../../../domain/entities/live_workout.dart';
import 'route_map.dart';

class LiveMap extends StatelessWidget {
  const LiveMap({required this.live, super.key});

  static const double minHeight = 120;
  static const double maxHeight = 210;

  final LiveWorkout live;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.lg);
    return Flexible(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: minHeight,
          maxHeight: maxHeight,
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: SizedBox.expand(
              child: RouteMap(
                identifier: 'live_workout_map',
                points: live.route,
                fit: BoxFit.cover,
                showHead: true,
                locating: live.locating,
                caption: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
