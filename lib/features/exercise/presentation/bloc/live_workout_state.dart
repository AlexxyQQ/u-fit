part of 'live_workout_cubit.dart';

final class LiveWorkoutState extends Equatable {
  const LiveWorkoutState({
    this.live,
    this.age = defaultAge,
    this.unit = DistanceUnit.kilometres,
    this.finished,
    this.finishing = false,
    this.finishFailed = false,
    this.failure,
  });

  static const int defaultAge = 25;

  final LiveWorkout? live;
  final int age;
  final DistanceUnit unit;
  final Workout? finished;
  final bool finishing;
  final bool finishFailed;
  final Failure? failure;

  bool get paused => live?.isPaused ?? false;

  bool get canFinish => live?.canFinish ?? false;

  bool get ended => live == null && finished == null && !finishing;

  int? get heartRate => live?.heartRate;

  String get sportName {
    final sport = live?.sport;
    return sport == null ? '' : sport.title;
  }

  String get stateLabel =>
      (paused
              ? LocaleKeys.features_exercise_live_paused
              : LocaleKeys.features_exercise_live_running)
          .tr();

  String get actionLabel =>
      (paused
              ? LocaleKeys.features_exercise_live_resume
              : LocaleKeys.features_exercise_live_pause)
          .tr();

  HeartZone? get zone {
    final bpm = heartRate;
    return bpm == null
        ? null
        : HeartZoneContent.fromHeartRate(bpm: bpm, age: age);
  }

  double zoneAt({required int bpm}) =>
      HeartZoneContent.position(bpm: bpm, age: age);

  String get heartLabel {
    final bpm = heartRate;
    final zone = this.zone;
    if (bpm == null || zone == null) {
      return LocaleKeys.features_exercise_live_heartUnavailable.tr();
    }
    return LocaleKeys.features_exercise_live_heartLabel.tr(
      namedArgs: {'bpm': '$bpm', 'zone': '${zone.number}', 'name': zone.title},
    );
  }

  String? get failureText {
    final failure = this.failure;
    if (failure == null) {
      return null;
    }
    return finishFailed
        ? LocaleKeys.features_exercise_toast_finishFailed.tr()
        : failure.displayText;
  }

  List<WorkoutStat> statsFor({required bool watchReady}) {
    final live = this.live;
    if (live == null) {
      return const [];
    }
    final distance = WorkoutStat(
      identifier: 'live_workout_distance',
      glyph: Glyphs.ruler,
      label: LocaleKeys.features_exercise_stats_distance.tr(),
      value: WorkoutText.distance(meters: live.meters, unit: unit),
      tint: WorkoutTint.distance,
    );
    final calories = WorkoutStat(
      identifier: 'live_workout_calories',
      glyph: Glyphs.flame,
      label: LocaleKeys.features_exercise_stats_calories.tr(),
      value: WorkoutText.calories(kcal: live.calories),
      tint: WorkoutTint.calories,
    );
    if (live.sport.countsLaps) {
      return [
        distance,
        WorkoutStat(
          identifier: 'live_workout_pace',
          glyph: Glyphs.pace,
          label: LocaleKeys.features_exercise_stats_per100.tr(),
          value: live.laps > 0
              ? WorkoutText.per100(seconds: live.seconds, meters: live.meters)
              : LocaleKeys.features_exercise_units_none.tr(),
          tint: WorkoutTint.pace,
        ),
        calories,
      ];
    }
    if (!live.sport.hasRoute) {
      return [calories];
    }
    return [
      distance,
      WorkoutStat(
        identifier: 'live_workout_pace',
        glyph: Glyphs.pace,
        label: LocaleKeys.features_exercise_stats_pace.tr(),
        value: WorkoutText.pace(
          seconds: live.seconds,
          meters: live.meters,
          unit: unit,
        ),
        tint: WorkoutTint.pace,
      ),
      WorkoutStat(
        identifier: 'live_workout_steps',
        glyph: Glyphs.steps,
        label: LocaleKeys.features_exercise_stats_steps.tr(),
        value: watchReady
            ? NumberFormat.decimalPattern().format(live.steps)
            : LocaleKeys.features_exercise_units_none.tr(),
        tint: WorkoutTint.steps,
      ),
      calories,
    ];
  }

  LiveWorkoutState copyWith({
    ValueGetter<LiveWorkout?>? live,
    int? age,
    DistanceUnit? unit,
    ValueGetter<Workout?>? finished,
    bool? finishing,
    bool? finishFailed,
    ValueGetter<Failure?>? failure,
  }) => LiveWorkoutState(
    live: live == null ? this.live : live(),
    age: age ?? this.age,
    unit: unit ?? this.unit,
    finished: finished == null ? this.finished : finished(),
    finishing: finishing ?? this.finishing,
    finishFailed: finishFailed ?? this.finishFailed,
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [
    live,
    age,
    unit,
    finished,
    finishing,
    finishFailed,
    failure,
  ];
}
