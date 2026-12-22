import 'package:flutter/material.dart';

import '../../../../../home/presentation/views/widgets/home/page_head.dart';
import '../../../bloc/live_workout_cubit.dart';
import 'live_state_chip.dart';

class LiveWorkoutHead extends StatelessWidget {
  const LiveWorkoutHead({required this.state, super.key});

  final LiveWorkoutState state;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Expanded(
        child: PageHead(
          identifier: 'live_workout_title',
          title: state.sportName,
        ),
      ),
      LiveStateChip(label: state.stateLabel, paused: state.paused),
    ],
  );
}
