import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/presentation/design/app_spacing.dart';
import '../../../bloc/live_workout_cubit.dart';
import 'lap_row.dart';
import 'live_dial.dart';
import 'live_heart_card.dart';
import 'live_map.dart';
import 'live_time.dart';
import 'pool_length_row.dart';
import 'workout_stat_grid.dart';

class LiveWorkoutBody extends StatelessWidget {
  const LiveWorkoutBody({
    required this.state,
    required this.watchReady,
    super.key,
  });

  static const double timeSize = 58;
  static const double valueSize = 22;

  final LiveWorkoutState state;
  final bool watchReady;

  @override
  Widget build(BuildContext context) {
    final live = state.live;
    if (live == null) {
      return const SizedBox.shrink();
    }
    final cubit = context.read<LiveWorkoutCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        if (live.sport.hasRoute) ...[
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: LiveTime(
              seconds: live.seconds,
              size: timeSize,
              paused: state.paused,
            ),
          ),
          LiveMap(live: live),
        ] else
          LiveDial(seconds: live.seconds, paused: state.paused),
        if (live.sport.countsLaps) ...[
          PoolLengthRow(
            selected: live.pool,
            onSelected: (pool) => unawaited(cubit.setPool(pool: pool)),
          ),
          LapRow(
            laps: live.laps,
            onChanged: (delta) => unawaited(cubit.changeLaps(delta: delta)),
          ),
        ],
        if (live.sport.tracksHeart) LiveHeartCard(state: state),
        WorkoutStatGrid(
          items: state.statsFor(watchReady: watchReady),
          valueSize: valueSize,
          splitUnit: true,
        ),
      ],
    );
  }
}
