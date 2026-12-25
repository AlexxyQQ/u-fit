import 'dart:async';
import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/generic/data/async_lock.dart';
import '../../../../core/services/watch_link/domain/entities/health_records.dart';
import '../../../../core/services/watch_link/domain/enums/sleep_stage.dart';
import '../../../../core/services/watch_link/domain/enums/spot_kind.dart';
import '../../../../core/services/watch_link/domain/watch_health_protocol.dart';
import '../../../../core/storage/key_value_stores.dart';
import '../../domain/entities/health_day.dart';
import '../../domain/enums/health_section.dart';
import '../../domain/repositories/health_repository.dart';
import '../models/health_edits_model.dart';

@LazySingleton(as: IHealthRepository)
class HealthRepositoryImpl implements IHealthRepository {
  HealthRepositoryImpl({
    required IWatchHealthProtocol protocol,
    required IPreferencesStore preferences,
  }) : _protocol = protocol,
       _preferences = preferences;

  static const String _key = 'health.days';
  static const String editsKey = 'health.edits';
  static const int _watchDays = 7;
  static const int _keptDays = 30;

  final IWatchHealthProtocol _protocol;
  final IPreferencesStore _preferences;
  final AsyncLock _lock = AsyncLock();
  final StreamController<List<HealthDay>> _changes =
      StreamController<List<HealthDay>>.broadcast();

  @override
  Stream<List<HealthDay>> get changes => _changes.stream;

  @override
  List<HealthDay> readSaved() {
    final stored = _preferences.getString(key: _key);
    if (stored == null) {
      return const [];
    }
    try {
      return [
        for (final item in jsonDecode(stored) as List<Object?>)
          _fromJson(item! as Map<String, Object?>),
      ];
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  @override
  ResultFuture<List<HealthDay>> sync() => guard(() async {
    final now = DateTime.now();
    final answered = <HealthDay>[];
    final spots = {
      for (final kind in SpotKind.values)
        kind: await _protocol.readSpot(kind: kind) ?? const <SpotReading>[],
    };
    for (var ago = 0; ago < _watchDays; ago++) {
      final date = DateTime(now.year, now.month, now.day - ago);
      bool onDay(SpotReading reading) =>
          DateTime(reading.time.year, reading.time.month, reading.time.day) ==
          date;
      final read = summarise(
        date: date,
        activity: await _protocol.readActivity(daysAgo: ago),
        sleep: await _protocol.readSleep(daysAgo: ago),
        heart: await _protocol.readHeartRate(daysAgo: ago),
        stress: await _protocol.readStress(daysAgo: ago),
        heartSpots: spots[SpotKind.heart]!.where(onDay).toList(),
        pressureSpots: spots[SpotKind.pressure]!.where(onDay).toList(),
        oxygenSpots: spots[SpotKind.oxygen]!.where(onDay).toList(),
      );
      if (!read.isEmpty) {
        answered.add(read);
      }
    }
    if (answered.isEmpty) {
      throw const RequestTimeoutException(
        debugMessage: 'The watch sent no health records',
      );
    }
    return _lock.synchronized(() async {
      final edits = _readEdits();
      final days = {for (final day in readSaved()) day.date: day};
      for (final read in answered) {
        if (edits.isDeleted(read.date)) {
          continue;
        }
        final older = days[read.date];
        final merged = (older == null ? read : read.over(older)).takeSections(
          sections: edits.lockedOn(read.date),
          from: older,
        );
        if (merged.hasData) {
          days[read.date] = merged;
        }
      }
      return _save(days: days);
    });
  });

  @override
  ResultFuture<List<HealthDay>> editSection({
    required HealthDay day,
    required HealthSection section,
  }) => guard(
    () => _lock.synchronized(() async {
      final days = {for (final saved in readSaved()) saved.date: saved};
      final base = days[day.date] ?? HealthDay(date: day.date);
      days[day.date] = base.takeSections(sections: {section}, from: day);
      return _save(
        days: days,
        edits: _readEdits().lock(date: day.date, section: section),
      );
    }),
  );

  @override
  ResultFuture<List<HealthDay>> deleteSection({
    required DateTime date,
    required HealthSection section,
  }) => guard(
    () => _lock.synchronized(() async {
      final days = {for (final saved in readSaved()) saved.date: saved};
      final base = days[date];
      if (base != null) {
        days[date] = base.takeSections(sections: {section});
      }
      return _save(
        days: days,
        edits: _readEdits().lock(date: date, section: section),
      );
    }),
  );

  @override
  ResultFuture<List<HealthDay>> deleteDay({required DateTime date}) => guard(
    () => _lock.synchronized(() async {
      final days = {for (final saved in readSaved()) saved.date: saved}
        ..remove(date);
      return _save(
        days: days,
        edits: _readEdits().erase(date: date),
      );
    }),
  );

  HealthEditsModel _readEdits() {
    final stored = _preferences.getString(key: editsKey);
    if (stored == null) {
      return const HealthEditsModel();
    }
    try {
      return HealthEditsModel.fromJson(
        jsonDecode(stored) as Map<String, dynamic>,
      );
    } on FormatException {
      return const HealthEditsModel();
    } on TypeError {
      return const HealthEditsModel();
    }
  }

  Future<List<HealthDay>> _save({
    required Map<DateTime, HealthDay> days,
    HealthEditsModel? edits,
  }) async {
    final kept =
        (days.values.where((day) => day.hasData).toList()
              ..sort((a, b) => b.date.compareTo(a.date)))
            .take(_keptDays)
            .toList();
    if (edits != null) {
      final now = DateTime.now();
      await _preferences.setString(
        key: editsKey,
        value: jsonEncode(
          edits
              .since(date: DateTime(now.year, now.month, now.day - _keptDays))
              .toJson(),
        ),
      );
    }
    await _preferences.setString(
      key: _key,
      value: jsonEncode([for (final day in kept) _toJson(day)]),
    );
    _changes.add(kept);
    return kept;
  }

  static HealthDay summarise({
    required DateTime date,
    required ActivityTotals? activity,
    required List<SleepSegment>? sleep,
    required List<int>? heart,
    List<int>? stress,
    List<SpotReading> heartSpots = const [],
    List<SpotReading> pressureSpots = const [],
    List<SpotReading> oxygenSpots = const [],
  }) {
    int? minutes(SleepStage stage) => sleep == null || sleep.isEmpty
        ? null
        : sleep
              .where((segment) => segment.stage == stage)
              .fold<int>(0, (sum, segment) => sum + segment.minutes);
    final asleep = [
      ...?sleep?.where((segment) => segment.stage != SleepStage.awake),
    ];
    // The night runs from the first to the last stage that is not awake, so
    // awake time at either edge is not counted as bedtime or waking.
    final wake = asleep.lastOrNull;
    // The watch only logs a beat series when automatic heart rate is on, so
    // readings taken by hand fill in for it.
    final beats = [
      ...?heart?.where((value) => value > 0),
      for (final spot in heartSpots) spot.value,
    ]..sort();
    final scores = [...?stress?.where((value) => value > 0)];
    SpotReading? latest(List<SpotReading> spots) => spots.isEmpty
        ? null
        : spots.reduce((a, b) => b.time.isAfter(a.time) ? b : a);
    final pressure = latest(pressureSpots);
    final oxygen = latest(oxygenSpots);
    List<SpotReading> series(List<int>? values, int stepMinutes) => [
      for (var i = 0; i < (values?.length ?? 0); i++)
        if (values![i] > 0)
          SpotReading(
            time: DateTime(date.year, date.month, date.day, 0, i * stepMinutes),
            value: values[i],
          ),
    ];
    List<SpotReading> sorted(Iterable<SpotReading> readings) =>
        readings.toList()..sort((a, b) => a.time.compareTo(b.time));
    return HealthDay(
      date: date,
      heartReadings: sorted([...series(heart, 5), ...heartSpots]),
      stressReadings: series(stress, 30),
      oxygenReadings: sorted(oxygenSpots),
      pressureReadings: sorted(pressureSpots),
      steps: activity?.steps,
      distanceMeters: activity?.distanceMeters,
      calories: activity?.calories,
      deepMinutes: minutes(SleepStage.deep),
      lightMinutes: minutes(SleepStage.light),
      remMinutes: minutes(SleepStage.rem),
      awakeMinutes: minutes(SleepStage.awake),
      heartLow: beats.firstOrNull,
      heartAverage: beats.isEmpty
          ? null
          : (beats.reduce((a, b) => a + b) / beats.length).round(),
      heartHigh: beats.lastOrNull,
      stressAverage: scores.isEmpty
          ? null
          : (scores.reduce((a, b) => a + b) / scores.length).round(),
      systolic: pressure?.value,
      diastolic: pressure?.second,
      oxygen: oxygen?.value,
      sleepStart: asleep.firstOrNull?.start,
      sleepEnd: wake == null ? null : (wake.start + wake.minutes) % 1440,
    );
  }

  static Map<String, Object?> _toJson(HealthDay day) => {
    'date': day.date.toIso8601String(),
    'steps': day.steps,
    'distance': day.distanceMeters,
    'calories': day.calories,
    'deep': day.deepMinutes,
    'light': day.lightMinutes,
    'rem': day.remMinutes,
    'awake': day.awakeMinutes,
    'heartLow': day.heartLow,
    'heartAverage': day.heartAverage,
    'heartHigh': day.heartHigh,
    'stress': day.stressAverage,
    'systolic': day.systolic,
    'diastolic': day.diastolic,
    'oxygen': day.oxygen,
    'sleepStart': day.sleepStart,
    'sleepEnd': day.sleepEnd,
    'heartReadings': _readingsToJson(day, day.heartReadings),
    'oxygenReadings': _readingsToJson(day, day.oxygenReadings),
    'pressureReadings': _readingsToJson(day, day.pressureReadings),
    'stressReadings': _readingsToJson(day, day.stressReadings),
  };

  static List<List<int>> _readingsToJson(
    HealthDay day,
    List<SpotReading> readings,
  ) => [
    for (final reading in readings)
      [
        reading.time.difference(day.date).inMinutes,
        reading.value,
        reading.second,
      ],
  ];

  static List<SpotReading> _readingsFromJson(DateTime date, Object? stored) => [
    if (stored != null)
      for (final triple in (stored as List<Object?>).cast<List<Object?>>())
        SpotReading(
          time: DateTime(date.year, date.month, date.day, 0, triple[0]! as int),
          value: triple[1]! as int,
          second: triple[2]! as int,
        ),
  ];

  static HealthDay _fromJson(Map<String, Object?> json) {
    int? number(String key) => json[key] as int?;
    final date = DateTime.parse(json['date']! as String);
    return HealthDay(
      date: date,
      heartReadings: _readingsFromJson(date, json['heartReadings']),
      oxygenReadings: _readingsFromJson(date, json['oxygenReadings']),
      pressureReadings: _readingsFromJson(date, json['pressureReadings']),
      stressReadings: _readingsFromJson(date, json['stressReadings']),
      steps: number('steps'),
      distanceMeters: number('distance'),
      calories: number('calories'),
      deepMinutes: number('deep'),
      lightMinutes: number('light'),
      remMinutes: number('rem'),
      awakeMinutes: number('awake'),
      heartLow: number('heartLow'),
      heartAverage: number('heartAverage'),
      heartHigh: number('heartHigh'),
      stressAverage: number('stress'),
      systolic: number('systolic'),
      diastolic: number('diastolic'),
      oxygen: number('oxygen'),
      sleepStart: number('sleepStart'),
      sleepEnd: number('sleepEnd'),
    );
  }
}
