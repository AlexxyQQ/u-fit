import 'package:equatable/equatable.dart';

import '../../../../core/services/watch_link/domain/entities/health_records.dart';
import '../enums/health_section.dart';

/// One day of records. A null number was never read from the watch.
class HealthDay extends Equatable {
  const HealthDay({
    required this.date,
    this.steps,
    this.distanceMeters,
    this.calories,
    this.deepMinutes,
    this.lightMinutes,
    this.remMinutes,
    this.awakeMinutes,
    this.heartLow,
    this.heartAverage,
    this.heartHigh,
    this.stressAverage,
    this.systolic,
    this.diastolic,
    this.oxygen,
    this.sleepStart,
    this.sleepEnd,
    this.heartReadings = const [],
    this.oxygenReadings = const [],
    this.pressureReadings = const [],
    this.stressReadings = const [],
  });

  /// Midnight at the start of the day.
  final DateTime date;
  final int? steps;
  final int? distanceMeters;
  final int? calories;
  final int? deepMinutes;
  final int? lightMinutes;
  final int? remMinutes;
  final int? awakeMinutes;
  final int? heartLow;
  final int? heartAverage;
  final int? heartHigh;
  final int? stressAverage;

  /// The day's last blood pressure and blood oxygen readings.
  final int? systolic;
  final int? diastolic;
  final int? oxygen;

  /// Minutes after midnight (0 to 1439) of the first and last moment asleep.
  /// The start is usually the evening before, so it is later than the end.
  final int? sleepStart;
  final int? sleepEnd;

  final List<SpotReading> heartReadings;
  final List<SpotReading> oxygenReadings;
  final List<SpotReading> pressureReadings;
  final List<SpotReading> stressReadings;

  int get sleepMinutes =>
      (deepMinutes ?? 0) + (lightMinutes ?? 0) + (remMinutes ?? 0);

  bool get isEmpty =>
      steps == null &&
      deepMinutes == null &&
      heartLow == null &&
      stressAverage == null &&
      systolic == null &&
      oxygen == null;

  bool get hasData =>
      steps != null ||
      distanceMeters != null ||
      calories != null ||
      deepMinutes != null ||
      lightMinutes != null ||
      remMinutes != null ||
      awakeMinutes != null ||
      sleepStart != null ||
      sleepEnd != null ||
      heartLow != null ||
      heartAverage != null ||
      heartHigh != null ||
      stressAverage != null ||
      systolic != null ||
      diastolic != null ||
      oxygen != null ||
      heartReadings.isNotEmpty ||
      oxygenReadings.isNotEmpty ||
      pressureReadings.isNotEmpty ||
      stressReadings.isNotEmpty;

  HealthDay takeSections({
    required Set<HealthSection> sections,
    HealthDay? from,
  }) {
    T? pick<T>(HealthSection section, T? mine, T? Function(HealthDay) theirs) =>
        sections.contains(section)
        ? (from == null ? null : theirs(from))
        : mine;
    List<SpotReading> readings(
      HealthSection section,
      List<SpotReading> mine,
      List<SpotReading> Function(HealthDay) theirs,
    ) => sections.contains(section)
        ? (from == null ? const [] : theirs(from))
        : mine;
    return HealthDay(
      date: date,
      steps: pick(HealthSection.steps, steps, (day) => day.steps),
      distanceMeters: pick(
        HealthSection.steps,
        distanceMeters,
        (day) => day.distanceMeters,
      ),
      calories: pick(HealthSection.calories, calories, (day) => day.calories),
      deepMinutes: pick(
        HealthSection.sleep,
        deepMinutes,
        (day) => day.deepMinutes,
      ),
      lightMinutes: pick(
        HealthSection.sleep,
        lightMinutes,
        (day) => day.lightMinutes,
      ),
      remMinutes: pick(
        HealthSection.sleep,
        remMinutes,
        (day) => day.remMinutes,
      ),
      awakeMinutes: pick(
        HealthSection.sleep,
        awakeMinutes,
        (day) => day.awakeMinutes,
      ),
      sleepStart: pick(
        HealthSection.sleep,
        sleepStart,
        (day) => day.sleepStart,
      ),
      sleepEnd: pick(HealthSection.sleep, sleepEnd, (day) => day.sleepEnd),
      heartLow: pick(HealthSection.heart, heartLow, (day) => day.heartLow),
      heartAverage: pick(
        HealthSection.heart,
        heartAverage,
        (day) => day.heartAverage,
      ),
      heartHigh: pick(HealthSection.heart, heartHigh, (day) => day.heartHigh),
      heartReadings: readings(
        HealthSection.heart,
        heartReadings,
        (day) => day.heartReadings,
      ),
      stressAverage: pick(
        HealthSection.stress,
        stressAverage,
        (day) => day.stressAverage,
      ),
      stressReadings: readings(
        HealthSection.stress,
        stressReadings,
        (day) => day.stressReadings,
      ),
      systolic: pick(HealthSection.pressure, systolic, (day) => day.systolic),
      diastolic: pick(
        HealthSection.pressure,
        diastolic,
        (day) => day.diastolic,
      ),
      pressureReadings: readings(
        HealthSection.pressure,
        pressureReadings,
        (day) => day.pressureReadings,
      ),
      oxygen: pick(HealthSection.oxygen, oxygen, (day) => day.oxygen),
      oxygenReadings: readings(
        HealthSection.oxygen,
        oxygenReadings,
        (day) => day.oxygenReadings,
      ),
    );
  }

  /// Keeps an earlier value where this reading has none.
  HealthDay over(HealthDay older) => HealthDay(
    date: date,
    steps: steps ?? older.steps,
    distanceMeters: distanceMeters ?? older.distanceMeters,
    calories: calories ?? older.calories,
    deepMinutes: deepMinutes ?? older.deepMinutes,
    lightMinutes: lightMinutes ?? older.lightMinutes,
    remMinutes: remMinutes ?? older.remMinutes,
    awakeMinutes: awakeMinutes ?? older.awakeMinutes,
    heartLow: heartLow ?? older.heartLow,
    heartAverage: heartAverage ?? older.heartAverage,
    heartHigh: heartHigh ?? older.heartHigh,
    stressAverage: stressAverage ?? older.stressAverage,
    systolic: systolic ?? older.systolic,
    diastolic: diastolic ?? older.diastolic,
    oxygen: oxygen ?? older.oxygen,
    sleepStart: sleepStart ?? older.sleepStart,
    sleepEnd: sleepEnd ?? older.sleepEnd,
    heartReadings: heartReadings.isEmpty ? older.heartReadings : heartReadings,
    oxygenReadings: oxygenReadings.isEmpty
        ? older.oxygenReadings
        : oxygenReadings,
    pressureReadings: pressureReadings.isEmpty
        ? older.pressureReadings
        : pressureReadings,
    stressReadings: stressReadings.isEmpty
        ? older.stressReadings
        : stressReadings,
  );

  @override
  List<Object?> get props => [
    date,
    steps,
    distanceMeters,
    calories,
    deepMinutes,
    lightMinutes,
    remMinutes,
    awakeMinutes,
    heartLow,
    heartAverage,
    heartHigh,
    stressAverage,
    systolic,
    diastolic,
    oxygen,
    sleepStart,
    sleepEnd,
    heartReadings,
    oxygenReadings,
    pressureReadings,
    stressReadings,
  ];
}
