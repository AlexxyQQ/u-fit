import 'package:equatable/equatable.dart';

import '../enums/workout_tint.dart';

class WorkoutStat extends Equatable {
  const WorkoutStat({
    required this.identifier,
    required this.glyph,
    required this.label,
    required this.value,
    required this.tint,
  });

  final String identifier;
  final String glyph;
  final String label;
  final String value;
  final WorkoutTint tint;

  @override
  List<Object?> get props => [identifier, glyph, label, value, tint];
}
