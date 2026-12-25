import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/widgets/edit_field.dart';
import '../../domain/entities/workout.dart';
import '../../domain/enums/distance_unit.dart';
import '../../domain/enums/sport_kind.dart';

class WorkoutEditForm {
  const WorkoutEditForm({required this.workout, required this.unit});

  static const int maxMinutes = 1440;
  static const int maxMeters = 1000000;
  static const int maxLaps = 2000;
  static const int maxSteps = 200000;
  static const int maxCalories = 20000;
  static const int minHeart = 30;
  static const int maxHeart = 250;

  final Workout workout;
  final DistanceUnit unit;

  SportKind get sport => workout.sport;

  EditField get distanceField => EditField(
    id: 'distance',
    label:
        (unit == DistanceUnit.miles
                ? LocaleKeys.features_exercise_manage_field_distanceMi
                : LocaleKeys.features_exercise_manage_field_distanceKm)
            .tr(),
    value: workout.meters.round(),
    max: maxMeters,
    scale: unit.meters,
  );

  List<EditField> get fields => [
    EditField(
      id: 'minutes',
      label: LocaleKeys.features_exercise_manage_field_minutes.tr(),
      value: workout.seconds ~/ 60,
      max: maxMinutes,
    ),
    EditField(
      id: 'seconds',
      label: LocaleKeys.features_exercise_manage_field_seconds.tr(),
      value: workout.seconds % 60,
      max: 59,
    ),
    if (sport.hasRoute) distanceField,
    if (sport.countsLaps)
      EditField(
        id: 'laps',
        label: LocaleKeys.features_exercise_manage_field_laps.tr(),
        value: workout.laps,
        max: maxLaps,
      ),
    if (sport.hasSteps)
      EditField(
        id: 'steps',
        label: LocaleKeys.features_exercise_manage_field_steps.tr(),
        value: workout.steps,
        max: maxSteps,
      ),
    EditField(
      id: 'calories',
      label: LocaleKeys.features_exercise_manage_field_calories.tr(),
      value: workout.calories,
      max: maxCalories,
    ),
    if (sport.tracksHeart) ...[
      EditField(
        id: 'heartAverage',
        label: LocaleKeys.features_exercise_manage_field_heartAverage.tr(),
        value: workout.heartAverage,
        min: minHeart,
        max: maxHeart,
        optional: true,
      ),
      EditField(
        id: 'heartHigh',
        label: LocaleKeys.features_exercise_manage_field_heartHigh.tr(),
        value: workout.heartHigh,
        min: minHeart,
        max: maxHeart,
        optional: true,
      ),
    ],
  ];

  String? check(Map<String, int?> values) {
    if ((values['minutes'] ?? 0) * 60 + (values['seconds'] ?? 0) < 1) {
      return LocaleKeys.features_exercise_manage_error_timeZero.tr();
    }
    final average = values['heartAverage'];
    final high = values['heartHigh'];
    if (average == null && high == null) {
      return null;
    }
    if (average == null || high == null) {
      return LocaleKeys.features_exercise_manage_error_heartBoth.tr();
    }
    return high < average
        ? LocaleKeys.features_exercise_manage_error_heartOrder.tr()
        : null;
  }

  Workout apply(Map<String, int?> values) {
    final seconds = values['minutes']! * 60 + values['seconds']!;
    final laps = values['laps'] ?? workout.laps;
    final meters = sport.countsLaps
        ? (laps * workout.pool.meters).toDouble()
        : sport.hasRoute &&
              values['distance'] !=
                  distanceField.parse(distanceField.initialText)
        ? values['distance']!.toDouble()
        : workout.meters;
    final moved = seconds != workout.seconds || meters != workout.meters;
    return workout.copyWith(
      seconds: seconds,
      meters: meters,
      laps: laps,
      steps: values['steps'] ?? workout.steps,
      calories: values['calories']!,
      heartAverage: sport.tracksHeart
          ? values['heartAverage']
          : workout.heartAverage,
      heartHigh: sport.tracksHeart ? values['heartHigh'] : workout.heartHigh,
      kilometreSplits: moved ? const [] : workout.kilometreSplits,
      mileSplits: moved ? const [] : workout.mileSplits,
    );
  }
}
