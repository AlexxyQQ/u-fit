import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../domain/entities/workout.dart';
import '../../domain/enums/distance_unit.dart';

abstract final class WorkoutText {
  static String clock({required int seconds}) {
    final total = seconds < 0 ? 0 : seconds;
    final hours = total ~/ 3600;
    final minutes = (total ~/ 60) % 60;
    final remainder = total % 60;
    final secs = remainder.toString().padLeft(2, '0');
    if (hours > 0) {
      final mins = minutes.toString().padLeft(2, '0');
      return '$hours:$mins:$secs';
    }
    return '${total ~/ 60}:$secs';
  }

  static String distance({required double meters, required DistanceUnit unit}) {
    final value = (meters / unit.meters).toStringAsFixed(2);
    return switch (unit) {
      DistanceUnit.kilometres => LocaleKeys.features_exercise_units_km.tr(
        namedArgs: {'value': value},
      ),
      DistanceUnit.miles => LocaleKeys.features_exercise_units_mi.tr(
        namedArgs: {'value': value},
      ),
    };
  }

  static String pace({
    required int seconds,
    required double meters,
    required DistanceUnit unit,
  }) {
    if (meters <= 0) {
      return LocaleKeys.features_exercise_units_none.tr();
    }
    final perUnit = (seconds * unit.meters / meters).round();
    final value = clock(seconds: perUnit);
    return switch (unit) {
      DistanceUnit.kilometres => LocaleKeys.features_exercise_units_perKm.tr(
        namedArgs: {'value': value},
      ),
      DistanceUnit.miles => LocaleKeys.features_exercise_units_perMi.tr(
        namedArgs: {'value': value},
      ),
    };
  }

  static String per100({required int seconds, required double meters}) {
    if (meters <= 0) {
      return LocaleKeys.features_exercise_units_none.tr();
    }
    return clock(seconds: (seconds * 100 / meters).round());
  }

  static String calories({required int kcal}) =>
      LocaleKeys.features_exercise_units_kcal.tr(namedArgs: {'value': '$kcal'});

  static String when({
    required DateTime at,
    required DateTime now,
    required String locale,
  }) {
    final atDay = DateTime(at.year, at.month, at.day);
    final nowDay = DateTime(now.year, now.month, now.day);
    final difference = nowDay.difference(atDay).inDays;
    final time = DateFormat('HH:mm', locale).format(at);
    if (difference == 0) {
      return LocaleKeys.features_exercise_when_today.tr(
        namedArgs: {'time': time},
      );
    }
    if (difference == 1) {
      return LocaleKeys.features_exercise_when_yesterday.tr(
        namedArgs: {'time': time},
      );
    }
    final day = difference > 1 && difference < 7
        ? DateFormat.EEEE(locale).format(at)
        : DateFormat.MMMd(locale).format(at);
    return LocaleKeys.features_exercise_when_day.tr(
      namedArgs: {'day': day, 'time': time},
    );
  }

  static String line({required Workout w, required DistanceUnit unit}) => [
    if (w.meters > 0) distance(meters: w.meters, unit: unit),
    clock(seconds: w.seconds),
    calories(kcal: w.calories),
  ].join(' · ');
}
