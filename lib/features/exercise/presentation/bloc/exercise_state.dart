part of 'exercise_bloc.dart';

class ExerciseState extends Equatable {
  const ExerciseState({
    this.status = ExerciseStatus.loading,
    this.sport = SportKind.run,
    this.sort = WorkoutSort.newest,
    this.workouts = const [],
    this.live,
    this.unit = DistanceUnit.kilometres,
    this.weightKg = defaultWeightKg,
    this.starting = false,
    this.failure,
    this.notice,
  });

  static const int defaultWeightKg = 70;

  final ExerciseStatus status;
  final SportKind sport;
  final WorkoutSort sort;
  final List<Workout> workouts;
  final LiveWorkout? live;
  final DistanceUnit unit;
  final int weightKg;
  final bool starting;
  final Failure? failure;
  final WorkoutNotice? notice;

  List<Workout> get sorted => sort.apply(workouts);

  bool get isEmpty => workouts.isEmpty;

  double get totalMeters =>
      workouts.fold<double>(0, (sum, workout) => sum + workout.meters);

  int get totalCalories =>
      workouts.fold<int>(0, (sum, workout) => sum + workout.calories);

  String get totalsText {
    final distance = WorkoutText.distance(meters: totalMeters, unit: unit);
    final kcal = '$totalCalories';
    return workouts.length == 1
        ? LocaleKeys.features_exercise_history_totalsOne.tr(
            namedArgs: {'distance': distance, 'kcal': kcal},
          )
        : LocaleKeys.features_exercise_history_totals.tr(
            namedArgs: {
              'count': '${workouts.length}',
              'distance': distance,
              'kcal': kcal,
            },
          );
  }

  bool get showsBanner => live != null;

  String get bannerTitle {
    final current = live;
    if (current == null) {
      return '';
    }
    final key = current.isPaused
        ? LocaleKeys.features_exercise_session_paused
        : LocaleKeys.features_exercise_session_running;
    return key.tr(namedArgs: {'sport': current.sport.title});
  }

  String get bannerTime {
    final current = live;
    if (current == null) {
      return '';
    }
    final key = current.isPaused
        ? LocaleKeys.features_exercise_session_elapsedPaused
        : LocaleKeys.features_exercise_session_elapsedRunning;
    return key.tr(
      namedArgs: {'time': WorkoutText.clock(seconds: current.seconds)},
    );
  }

  String get startLabel {
    final current = live;
    return current == null
        ? sport.startLabel
        : LocaleKeys.features_exercise_start_return.tr(
            namedArgs: {'sport': current.sport.short},
          );
  }

  String get noteText => sport.note;

  String? get failureText => failure?.displayText;

  ExerciseState copyWith({
    ExerciseStatus? status,
    SportKind? sport,
    WorkoutSort? sort,
    List<Workout>? workouts,
    LiveWorkout? Function()? live,
    DistanceUnit? unit,
    int? weightKg,
    bool? starting,
    Failure? Function()? failure,
    WorkoutNotice? Function()? notice,
  }) => ExerciseState(
    status: status ?? this.status,
    sport: sport ?? this.sport,
    sort: sort ?? this.sort,
    workouts: workouts ?? this.workouts,
    live: live == null ? this.live : live(),
    unit: unit ?? this.unit,
    weightKg: weightKg ?? this.weightKg,
    starting: starting ?? this.starting,
    failure: failure == null ? this.failure : failure(),
    notice: notice == null ? this.notice : notice(),
  );

  @override
  List<Object?> get props => [
    status,
    sport,
    sort,
    workouts,
    live,
    unit,
    weightKg,
    starting,
    failure,
    notice,
  ];
}
