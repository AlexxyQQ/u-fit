import 'package:flutter/material.dart';

import '../../../bloc/workout_cubit.dart';
import 'pool_picture.dart';
import 'route_map.dart';
import 'workout_hero_foot.dart';
import 'workout_ring_hero.dart';

class WorkoutHero extends StatelessWidget {
  const WorkoutHero({required this.state, super.key});

  static const double mapAspect = 300 / 160;

  final WorkoutState state;

  @override
  Widget build(BuildContext context) {
    final workout = state.workout;
    if (workout == null) {
      return const SizedBox.shrink();
    }
    final sport = workout.sport;
    return Semantics(
      key: const Key('workout_hero'),
      identifier: 'workout_hero',
      container: true,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: sport.hasRoute
            ? Column(
                children: [
                  AspectRatio(
                    aspectRatio: mapAspect,
                    child: RouteMap(
                      identifier: 'workout_map',
                      points: workout.route,
                      fit: BoxFit.contain,
                      showHead: true,
                    ),
                  ),
                  WorkoutHeroFoot(distance: state.distanceText),
                ],
              )
            : sport.countsLaps
            ? PoolPicture(state: state)
            : WorkoutRingHero(seconds: workout.seconds),
      ),
    );
  }
}
