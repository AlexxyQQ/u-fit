import 'package:equatable/equatable.dart';

import '../enums/sleep_stage.dart';

class ActivityTotals extends Equatable {
  const ActivityTotals({
    required this.steps,
    required this.distanceMeters,
    required this.calories,
  });

  final int steps;
  final int distanceMeters;
  final int calories;

  @override
  List<Object?> get props => [steps, distanceMeters, calories];
}

class SleepSegment extends Equatable {
  const SleepSegment({
    required this.stage,
    required this.start,
    required this.minutes,
  });

  final SleepStage stage;

  /// Minutes after midnight.
  final int start;
  final int minutes;

  @override
  List<Object?> get props => [stage, start, minutes];
}

/// A reading the watch stored with its time. [second] is the diastolic
/// pressure for blood pressure readings and 0 otherwise.
class SpotReading extends Equatable {
  const SpotReading({required this.time, required this.value, this.second = 0});

  /// Wall clock time on the wearer's side.
  final DateTime time;
  final int value;
  final int second;

  @override
  List<Object?> get props => [time, value, second];
}
