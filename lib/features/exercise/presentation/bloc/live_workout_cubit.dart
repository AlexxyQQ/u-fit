import 'dart:async';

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
import '../../../../core/presentation/failure_text.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../watch_settings/domain/usecases/read_watch_option_use_case.dart';
import '../../../watch_settings/domain/usecases/read_watch_units_use_case.dart';
import '../../domain/entities/live_workout.dart';
import '../../domain/entities/workout.dart';
import '../../domain/enums/distance_unit.dart';
import '../../domain/enums/pool_length.dart';
import '../../domain/usecases/change_workout_laps_use_case.dart';
import '../../domain/usecases/finish_workout_use_case.dart';
import '../../domain/usecases/observe_live_workout_use_case.dart';
import '../../domain/usecases/set_pool_length_use_case.dart';
import '../../domain/usecases/toggle_workout_pause_use_case.dart';
import '../enums/heart_zone_content.dart';
import '../enums/sport_kind_content.dart';
import '../enums/workout_tint.dart';
import '../extensions/workout_text.dart';
import '../models/workout_stat.dart';

part 'live_workout_state.dart';

@injectable
class LiveWorkoutCubit extends Cubit<LiveWorkoutState> {
  LiveWorkoutCubit({
    required ObserveLiveWorkoutUseCase observeLive,
    required ToggleWorkoutPauseUseCase togglePause,
    required ChangeWorkoutLapsUseCase changeLaps,
    required SetPoolLengthUseCase setPoolLength,
    required FinishWorkoutUseCase finishWorkout,
    required ReadWatchOptionUseCase readOption,
    required ReadWatchUnitsUseCase readUnits,
  }) : _observeLive = observeLive,
       _togglePause = togglePause,
       _changeLaps = changeLaps,
       _setPoolLength = setPoolLength,
       _finishWorkout = finishWorkout,
       _readOption = readOption,
       _readUnits = readUnits,
       super(LiveWorkoutState(live: observeLive.current));

  static const int ageIndex = 2;

  final ObserveLiveWorkoutUseCase _observeLive;
  final ToggleWorkoutPauseUseCase _togglePause;
  final ChangeWorkoutLapsUseCase _changeLaps;
  final SetPoolLengthUseCase _setPoolLength;
  final FinishWorkoutUseCase _finishWorkout;
  final ReadWatchOptionUseCase _readOption;
  final ReadWatchUnitsUseCase _readUnits;

  StreamSubscription<LiveWorkout?>? _subscription;

  Future<void> start() async {
    await _subscription?.cancel();
    _subscription = _observeLive().listen((live) {
      if (!isClosed) {
        emit(state.copyWith(live: () => live));
      }
    });
    final profile = await _readOption(option: WatchOption.profile);
    final units = await _readUnits();
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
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
    );
  }

  Future<void> togglePause() async {
    final result = await _togglePause();
    _apply(result: result);
  }

  Future<void> changeLaps({required int delta}) async {
    final result = await _changeLaps(delta: delta);
    _apply(result: result);
  }

  Future<void> setPool({required PoolLength pool}) async {
    final result = await _setPoolLength(pool: pool);
    _apply(result: result);
  }

  Future<void> finish() async {
    if (state.finishing) {
      return;
    }
    emit(
      state.copyWith(finishing: true, finishFailed: false, failure: () => null),
    );
    final result = await _finishWorkout();
    if (isClosed) {
      return;
    }
    emit(
      result.fold(
        (failure) => state.copyWith(
          finishing: false,
          finishFailed:
              failure.messageKey != LocaleKeys.features_exercise_toast_tooShort,
          failure: () => failure,
        ),
        (workout) => state.copyWith(finishing: false, finished: () => workout),
      ),
    );
  }

  void _apply({required Either<Failure, LiveWorkout> result}) {
    if (isClosed) {
      return;
    }
    emit(
      result.fold(
        (failure) =>
            state.copyWith(finishFailed: false, failure: () => failure),
        (live) => state.copyWith(live: () => live, failure: () => null),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
