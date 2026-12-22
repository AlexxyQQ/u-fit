part of 'workout_cubit.dart';

final class WorkoutState extends Equatable {
  const WorkoutState({
    this.status = ExerciseStatus.loading,
    this.workout,
    this.age = defaultAge,
    this.unit = DistanceUnit.kilometres,
    this.saving = false,
    this.notice,
    this.failure,
  });

  static const int defaultAge = 25;

  final ExerciseStatus status;
  final Workout? workout;
  final int age;
  final DistanceUnit unit;
  final bool saving;
  final WorkoutNotice? notice;
  final Failure? failure;

  bool get saved => workout?.saved ?? false;

  bool get shared => workout?.sharedToStrava ?? false;

  String get sportName {
    final sport = workout?.sport;
    return sport == null ? '' : sport.title;
  }

  HeartZone? get zone {
    final average = workout?.heartAverage;
    return average == null
        ? null
        : HeartZoneContent.fromHeartRate(bpm: average, age: age);
  }

  double zoneAt({required int bpm}) =>
      HeartZoneContent.position(bpm: bpm, age: age);

  List<int> get splits {
    final workout = this.workout;
    return workout == null || !workout.sport.hasRoute
        ? const []
        : workout.splitsIn(unit: unit);
  }

  int get slowest => splits.isEmpty ? 0 : splits.reduce(max);

  int get fastest => splits.isEmpty ? 0 : splits.reduce(min);

  int get fastestIndex => splits.isEmpty ? -1 : splits.indexOf(fastest);

  String get unitName =>
      (unit == DistanceUnit.miles
              ? LocaleKeys.features_exercise_summary_unitMile
              : LocaleKeys.features_exercise_summary_unitKm)
          .tr();

  String get splitsLabel => LocaleKeys.features_exercise_summary_splitsLabel.tr(
    namedArgs: {
      'unit': unitName,
      'times': splits
          .map((seconds) => WorkoutText.clock(seconds: seconds))
          .join(', '),
      'index': '${fastestIndex + 1}',
      'time': WorkoutText.clock(seconds: fastest),
    },
  );

  String get heartLabel {
    final workout = this.workout;
    final zone = this.zone;
    if (workout == null || zone == null || !workout.hasHeart) {
      return '';
    }
    return LocaleKeys.features_exercise_summary_heartLabel.tr(
      namedArgs: {
        'avg': '${workout.heartAverage}',
        'max': '${workout.heartHigh}',
        'zone': '${zone.number}',
        'name': zone.title,
      },
    );
  }

  String get distanceText {
    final workout = this.workout;
    return workout == null
        ? ''
        : WorkoutText.distance(meters: workout.meters, unit: unit);
  }

  String get lapsLabel => LocaleKeys.features_exercise_summary_lapsOf.tr(
    namedArgs: {'pool': '${workout?.pool.meters ?? 0}'},
  );

  String get poolLabel => LocaleKeys.features_exercise_summary_poolLabel.tr(
    namedArgs: {
      'laps': '${workout?.laps ?? 0}',
      'pool': '${workout?.pool.meters ?? 0}',
    },
  );

  List<WorkoutStat> get stats {
    final workout = this.workout;
    if (workout == null) {
      return const [];
    }
    final sport = workout.sport;
    return [
      if (sport != SportKind.free)
        WorkoutStat(
          identifier: 'workout_time',
          glyph: Glyphs.clock,
          label: LocaleKeys.features_exercise_stats_time.tr(),
          value: WorkoutText.clock(seconds: workout.seconds),
          tint: WorkoutTint.time,
        ),
      if (sport.countsLaps) ...[
        WorkoutStat(
          identifier: 'workout_distance',
          glyph: Glyphs.ruler,
          label: LocaleKeys.features_exercise_stats_distance.tr(),
          value: distanceText,
          tint: WorkoutTint.distance,
        ),
        WorkoutStat(
          identifier: 'workout_pace',
          glyph: Glyphs.pace,
          label: LocaleKeys.features_exercise_stats_per100.tr(),
          value: WorkoutText.per100(
            seconds: workout.seconds,
            meters: workout.meters,
          ),
          tint: WorkoutTint.pace,
        ),
      ],
      if (sport.hasRoute)
        WorkoutStat(
          identifier: 'workout_pace',
          glyph: Glyphs.pace,
          label: LocaleKeys.features_exercise_stats_pace.tr(),
          value: WorkoutText.pace(
            seconds: workout.seconds,
            meters: workout.meters,
            unit: unit,
          ),
          tint: WorkoutTint.pace,
        ),
      if (workout.steps > 0)
        WorkoutStat(
          identifier: 'workout_steps',
          glyph: Glyphs.steps,
          label: LocaleKeys.features_exercise_stats_steps.tr(),
          value: NumberFormat.decimalPattern().format(workout.steps),
          tint: WorkoutTint.steps,
        ),
      WorkoutStat(
        identifier: 'workout_calories',
        glyph: Glyphs.flame,
        label: LocaleKeys.features_exercise_stats_calories.tr(),
        value: WorkoutText.calories(kcal: workout.calories),
        tint: WorkoutTint.calories,
      ),
    ];
  }

  WorkoutState copyWith({
    ExerciseStatus? status,
    ValueGetter<Workout?>? workout,
    int? age,
    DistanceUnit? unit,
    bool? saving,
    ValueGetter<WorkoutNotice?>? notice,
    ValueGetter<Failure?>? failure,
  }) => WorkoutState(
    status: status ?? this.status,
    workout: workout == null ? this.workout : workout(),
    age: age ?? this.age,
    unit: unit ?? this.unit,
    saving: saving ?? this.saving,
    notice: notice == null ? this.notice : notice(),
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [
    status,
    workout,
    age,
    unit,
    saving,
    notice,
    failure,
  ];
}
