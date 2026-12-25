import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/presentation/failure_text.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../watch_settings/domain/usecases/read_watch_option_use_case.dart';
import '../../../watch_settings/domain/usecases/read_watch_units_use_case.dart';
import '../../domain/entities/live_workout.dart';
import '../../domain/entities/workout.dart';
import '../../domain/enums/distance_unit.dart';
import '../../domain/enums/sport_kind.dart';
import '../../domain/params/start_workout_params.dart';
import '../../domain/usecases/delete_workout_use_case.dart';
import '../../domain/usecases/get_workouts_use_case.dart';
import '../../domain/usecases/observe_live_workout_use_case.dart';
import '../../domain/usecases/observe_workouts_use_case.dart';
import '../../domain/usecases/start_workout_use_case.dart';
import '../../domain/usecases/update_workout_use_case.dart';
import '../enums/exercise_status.dart';
import '../enums/sport_kind_content.dart';
import '../enums/workout_notice.dart';
import '../enums/workout_sort.dart';
import '../extensions/workout_text.dart';

part 'exercise_event.dart';
part 'exercise_state.dart';

@injectable
class ExerciseBloc extends Bloc<ExerciseEvent, ExerciseState> {
  ExerciseBloc({
    required GetWorkoutsUseCase getWorkouts,
    required ObserveWorkoutsUseCase observeWorkouts,
    required ObserveLiveWorkoutUseCase observeLive,
    required StartWorkoutUseCase startWorkout,
    required UpdateWorkoutUseCase updateWorkout,
    required DeleteWorkoutUseCase deleteWorkout,
    required ReadWatchOptionUseCase readOption,
    required ReadWatchUnitsUseCase readUnits,
  }) : _getWorkouts = getWorkouts,
       _observeWorkouts = observeWorkouts,
       _observeLive = observeLive,
       _startWorkout = startWorkout,
       _updateWorkout = updateWorkout,
       _deleteWorkout = deleteWorkout,
       _readOption = readOption,
       _readUnits = readUnits,
       super(ExerciseState(live: observeLive.current)) {
    on<ExerciseStarted>(_onStarted, transformer: restartable());
    on<ExerciseRetried>(_onRetried, transformer: droppable());
    on<ExerciseSportPicked>(_onSportPicked);
    on<ExerciseSortPicked>(_onSortPicked);
    on<ExerciseStartRequested>(_onStartRequested, transformer: sequential());
    on<ExerciseWorkoutEdited>(_onWorkoutEdited, transformer: sequential());
    on<ExerciseWorkoutDeleted>(_onWorkoutDeleted, transformer: sequential());
    on<ExerciseWorkoutsChanged>(_onWorkoutsChanged);
    on<ExerciseLiveChanged>(_onLiveChanged);
  }

  final GetWorkoutsUseCase _getWorkouts;
  final ObserveWorkoutsUseCase _observeWorkouts;
  final ObserveLiveWorkoutUseCase _observeLive;
  final StartWorkoutUseCase _startWorkout;
  final UpdateWorkoutUseCase _updateWorkout;
  final DeleteWorkoutUseCase _deleteWorkout;
  final ReadWatchOptionUseCase _readOption;
  final ReadWatchUnitsUseCase _readUnits;

  Future<void> _onStarted(
    ExerciseStarted event,
    Emitter<ExerciseState> emit,
  ) async {
    await Future.wait([
      _load(emit: emit),
      emit.onEach<List<Workout>>(
        _observeWorkouts(),
        onData: (workouts) => add(ExerciseWorkoutsChanged(workouts)),
      ),
      emit.onEach<LiveWorkout?>(
        _observeLive(),
        onData: (live) => add(ExerciseLiveChanged(live)),
      ),
    ]);
  }

  Future<void> _onRetried(
    ExerciseRetried event,
    Emitter<ExerciseState> emit,
  ) async {
    emit(state.copyWith(status: ExerciseStatus.loading, failure: () => null));
    await _load(emit: emit);
  }

  Future<void> _load({required Emitter<ExerciseState> emit}) async {
    final (workoutsResult, profileResult, unitsResult) = await (
      _getWorkouts(),
      _readOption(option: WatchOption.profile),
      _readUnits(),
    ).wait;
    final weightKg = profileResult.fold(
      (_) => ExerciseState.defaultWeightKg,
      (values) => values.length > 1 && values[1] > 0
          ? values[1]
          : ExerciseState.defaultWeightKg,
    );
    final unit = unitsResult.fold(
      (_) => DistanceUnit.kilometres,
      (code) => DistanceUnit.fromWatch(code: code),
    );
    workoutsResult.fold(
      (failure) => emit(
        state.copyWith(
          status: ExerciseStatus.failure,
          weightKg: weightKg,
          unit: unit,
          failure: () => failure,
        ),
      ),
      (workouts) => emit(
        state.copyWith(
          status: ExerciseStatus.ready,
          workouts: workouts,
          weightKg: weightKg,
          unit: unit,
          failure: () => null,
        ),
      ),
    );
  }

  void _onSportPicked(ExerciseSportPicked event, Emitter<ExerciseState> emit) {
    emit(state.copyWith(sport: event.sport));
  }

  void _onSortPicked(ExerciseSortPicked event, Emitter<ExerciseState> emit) {
    emit(state.copyWith(sort: event.sort));
  }

  Future<void> _onStartRequested(
    ExerciseStartRequested event,
    Emitter<ExerciseState> emit,
  ) async {
    if (state.live != null || state.starting) {
      return;
    }
    emit(state.copyWith(starting: true, failure: () => null));
    final result = await _startWorkout(
      params: StartWorkoutParams(sport: state.sport, weightKg: state.weightKg),
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(starting: false, failure: () => failure)),
      (live) => emit(
        state.copyWith(starting: false, live: () => live, failure: () => null),
      ),
    );
  }

  Future<void> _onWorkoutEdited(
    ExerciseWorkoutEdited event,
    Emitter<ExerciseState> emit,
  ) async {
    final result = await _updateWorkout(workout: event.workout);
    emit(
      state.copyWith(
        notice: () =>
            result.isRight() ? WorkoutNotice.edited : WorkoutNotice.editFailed,
      ),
    );
    emit(state.copyWith(notice: () => null));
  }

  Future<void> _onWorkoutDeleted(
    ExerciseWorkoutDeleted event,
    Emitter<ExerciseState> emit,
  ) async {
    final result = await _deleteWorkout(id: event.id);
    emit(
      state.copyWith(
        notice: () => result.isRight()
            ? WorkoutNotice.deleted
            : WorkoutNotice.deleteFailed,
      ),
    );
    emit(state.copyWith(notice: () => null));
  }

  void _onWorkoutsChanged(
    ExerciseWorkoutsChanged event,
    Emitter<ExerciseState> emit,
  ) {
    emit(
      state.copyWith(
        status: ExerciseStatus.ready,
        workouts: event.workouts,
        failure: () => null,
      ),
    );
  }

  void _onLiveChanged(ExerciseLiveChanged event, Emitter<ExerciseState> emit) {
    emit(state.copyWith(live: () => event.live));
  }
}
