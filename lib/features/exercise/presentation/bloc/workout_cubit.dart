import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/presentation/design/enums/heart_zone.dart';
import '../../../../core/presentation/design/glyphs.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../watch_settings/domain/usecases/read_watch_option_use_case.dart';
import '../../../watch_settings/domain/usecases/read_watch_units_use_case.dart';
import '../../domain/entities/workout.dart';
import '../../domain/enums/distance_unit.dart';
import '../../domain/enums/sport_kind.dart';
import '../../domain/usecases/delete_workout_use_case.dart';
import '../../domain/usecases/get_workout_use_case.dart';
import '../../domain/usecases/save_workout_use_case.dart';
import '../../domain/usecases/share_workout_to_strava_use_case.dart';
import '../../domain/usecases/update_workout_use_case.dart';
import '../enums/exercise_status.dart';
import '../enums/heart_zone_content.dart';
import '../enums/sport_kind_content.dart';
import '../enums/workout_notice.dart';
import '../enums/workout_tint.dart';
import '../extensions/workout_text.dart';
import '../models/workout_stat.dart';

part 'workout_state.dart';

@injectable
class WorkoutCubit extends Cubit<WorkoutState> {
  WorkoutCubit({
    @factoryParam required String id,
    required GetWorkoutUseCase getWorkout,
    required SaveWorkoutUseCase saveWorkout,
    required ShareWorkoutToStravaUseCase shareWorkout,
    required UpdateWorkoutUseCase updateWorkout,
    required DeleteWorkoutUseCase deleteWorkout,
    required ReadWatchOptionUseCase readOption,
    required ReadWatchUnitsUseCase readUnits,
  }) : _id = id,
       _getWorkout = getWorkout,
       _saveWorkout = saveWorkout,
       _shareWorkout = shareWorkout,
       _updateWorkout = updateWorkout,
       _deleteWorkout = deleteWorkout,
       _readOption = readOption,
       _readUnits = readUnits,
       super(const WorkoutState());

  static const int ageIndex = 2;

  final String _id;
  final GetWorkoutUseCase _getWorkout;
  final SaveWorkoutUseCase _saveWorkout;
  final ShareWorkoutToStravaUseCase _shareWorkout;
  final UpdateWorkoutUseCase _updateWorkout;
  final DeleteWorkoutUseCase _deleteWorkout;
  final ReadWatchOptionUseCase _readOption;
  final ReadWatchUnitsUseCase _readUnits;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: ExerciseStatus.loading,
        failure: () => null,
        notice: () => null,
      ),
    );
    final result = await _getWorkout(id: _id);
    final profile = await _readOption(option: WatchOption.profile);
    final units = await _readUnits();
    if (isClosed) {
      return;
    }
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: ExerciseStatus.failure,
          failure: () => failure,
          notice: () => WorkoutNotice.notFound,
        ),
        (workout) => state.copyWith(
          status: ExerciseStatus.ready,
          workout: () => workout,
          age: profile.fold(
            (_) => state.age,
            (values) => values.length > ageIndex && values[ageIndex] > 0
                ? values[ageIndex]
                : state.age,
          ),
          unit: units.fold(
            (_) => DistanceUnit.kilometres,
            (code) => DistanceUnit.fromWatch(code: code),
          ),
        ),
      ),
    );
  }

  Future<void> save() async {
    final workout = state.workout;
    if (state.saving || workout == null || workout.saved) {
      return;
    }
    emit(state.copyWith(saving: true));
    final result = await _saveWorkout(id: _id);
    if (isClosed) {
      return;
    }
    _announce(result: result, notice: WorkoutNotice.saved);
  }

  Future<void> shareToStrava() async {
    final workout = state.workout;
    if (state.saving || workout == null || workout.sharedToStrava) {
      return;
    }
    emit(state.copyWith(saving: true));
    final result = await _shareWorkout(id: _id);
    if (isClosed) {
      return;
    }
    _announce(result: result, notice: WorkoutNotice.stravaLater);
  }

  Future<void> edit({required Workout workout}) async {
    if (state.saving || !state.saved) {
      return;
    }
    emit(state.copyWith(saving: true));
    final result = await _updateWorkout(workout: workout);
    if (isClosed) {
      return;
    }
    _announce(
      result: result,
      notice: WorkoutNotice.edited,
      failed: WorkoutNotice.editFailed,
    );
  }

  Future<void> delete() async {
    if (state.saving || !state.saved) {
      return;
    }
    emit(state.copyWith(saving: true));
    final result = await _deleteWorkout(id: _id);
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        saving: false,
        notice: () => result.isRight()
            ? WorkoutNotice.deleted
            : WorkoutNotice.deleteFailed,
      ),
    );
    emit(state.copyWith(notice: () => null));
  }

  void _announce({
    required Either<Failure, Workout> result,
    required WorkoutNotice notice,
    WorkoutNotice failed = WorkoutNotice.saveFailed,
  }) {
    emit(
      result.fold(
        (failure) => state.copyWith(saving: false, notice: () => failed),
        (workout) => state.copyWith(
          saving: false,
          workout: () => workout,
          notice: () => notice,
        ),
      ),
    );
    emit(state.copyWith(notice: () => null));
  }
}
