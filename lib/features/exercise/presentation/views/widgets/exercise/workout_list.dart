import 'package:flutter/material.dart';

import '../../../../domain/entities/workout.dart';
import '../../../../domain/enums/distance_unit.dart';
import 'exercise_empty.dart';
import 'workout_row.dart';

class WorkoutList extends StatelessWidget {
  const WorkoutList({
    required this.workouts,
    required this.unit,
    required this.onSelected,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final List<Workout> workouts;
  final DistanceUnit unit;
  final ValueChanged<Workout> onSelected;
  final ValueChanged<Workout> onEdit;
  final ValueChanged<Workout> onDelete;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Semantics(
      key: const Key('exercise_workout_list'),
      identifier: 'exercise_workout_list',
      container: true,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: workouts.isEmpty
            ? const ExerciseEmpty()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, workout) in workouts.indexed) ...[
                    if (index > 0) const Divider(height: 1),
                    WorkoutRow(
                      workout: workout,
                      unit: unit,
                      now: now,
                      onTap: () => onSelected(workout),
                      onEdit: () => onEdit(workout),
                      onDelete: () => onDelete(workout),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
