import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/sport_kind.dart';

part 'start_workout_params.freezed.dart';

@freezed
abstract class StartWorkoutParams with _$StartWorkoutParams {
  const factory StartWorkoutParams({
    required SportKind sport,
    required int weightKg,
  }) = _StartWorkoutParams;
}
