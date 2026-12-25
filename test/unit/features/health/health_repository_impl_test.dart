import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/health_records.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/sleep_stage.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/spot_kind.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_health_protocol.dart';
import 'package:ultima_companion/core/storage/key_value_stores.dart';
import 'package:ultima_companion/features/health/data/repositories/health_repository_impl.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/domain/enums/health_section.dart';

class _Protocol extends Mock implements IWatchHealthProtocol {}

class _Preferences extends Fake implements IPreferencesStore {
  final values = <String, String>{};
  @override
  String? getString({required String key}) => values[key];
  @override
  Future<void> setString({required String key, required String value}) async =>
      values[key] = value;
}

void main() {
  late _Protocol protocol;
  late _Preferences preferences;
  late HealthRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(SpotKind.heart));

  setUp(() {
    protocol = _Protocol();
    preferences = _Preferences();
    repository = HealthRepositoryImpl(
      protocol: protocol,
      preferences: preferences,
    );
    when(
      () => protocol.readActivity(daysAgo: any(named: 'daysAgo')),
    ).thenAnswer((_) async => null);
    when(
      () => protocol.readSleep(daysAgo: any(named: 'daysAgo')),
    ).thenAnswer((_) async => null);
    when(
      () => protocol.readHeartRate(daysAgo: any(named: 'daysAgo')),
    ).thenAnswer((_) async => null);
    when(
      () => protocol.readStress(daysAgo: any(named: 'daysAgo')),
    ).thenAnswer((_) async => null);
    when(
      () => protocol.readSpot(kind: any(named: 'kind')),
    ).thenAnswer((_) async => null);
  });

  test('saves what the watch answered and keeps it on a later miss', () async {
    when(() => protocol.readActivity(daysAgo: 0)).thenAnswer(
      (_) async =>
          const ActivityTotals(steps: 5, distanceMeters: 4, calories: 1),
    );
    when(() => protocol.readSleep(daysAgo: 0)).thenAnswer(
      (_) async => const [
        SleepSegment(stage: SleepStage.deep, start: 0, minutes: 90),
      ],
    );
    expect((await repository.sync()).isRight(), isTrue);
    when(() => protocol.readSleep(daysAgo: 0)).thenAnswer((_) async => null);
    when(
      () => protocol.readHeartRate(daysAgo: 0),
    ).thenAnswer((_) async => [0, 60, 80]);
    await repository.sync();

    final day = repository.readSaved().single;
    expect(day.steps, 5);
    expect(day.sleepMinutes, 90);
    expect([day.sleepStart, day.sleepEnd], [0, 90]);
    expect([day.heartLow, day.heartAverage, day.heartHigh], [60, 70, 80]);
  });

  test(
    'fills heart, stress, pressure and oxygen from what the watch holds',
    () async {
      final today = DateTime.now();
      final noon = DateTime(today.year, today.month, today.day, 12);
      when(
        () => protocol.readStress(daysAgo: 0),
      ).thenAnswer((_) async => [0, 20, 40, 0]);
      when(
        () => protocol.readSpot(kind: SpotKind.heart),
      ).thenAnswer((_) async => [SpotReading(time: noon, value: 85)]);
      when(() => protocol.readSpot(kind: SpotKind.pressure)).thenAnswer(
        (_) async => [
          SpotReading(time: noon, value: 110, second: 70),
          SpotReading(
            time: noon.add(const Duration(hours: 1)),
            value: 120,
            second: 80,
          ),
        ],
      );
      when(
        () => protocol.readSpot(kind: SpotKind.oxygen),
      ).thenAnswer((_) async => [SpotReading(time: noon, value: 97)]);
      await repository.sync();

      final day = repository.readSaved().single;
      expect(day.heartAverage, 85);
      expect(day.stressAverage, 30);
      expect([day.systolic, day.diastolic], [120, 80]);
      expect(day.oxygen, 97);
    },
  );

  test('builds timed readings from watch series and manual spots', () {
    final date = DateTime(2026, 1, 2);
    final day = HealthRepositoryImpl.summarise(
      date: date,
      activity: null,
      sleep: null,
      heart: const [0, 60, 0, 70],
      stress: const [0, 20, 0, 40],
      heartSpots: [SpotReading(time: DateTime(2026, 1, 2, 0, 7), value: 65)],
      pressureSpots: [
        SpotReading(time: DateTime(2026, 1, 2, 9), value: 120, second: 80),
        SpotReading(time: DateTime(2026, 1, 2, 8), value: 110, second: 70),
      ],
      oxygenSpots: [
        SpotReading(time: DateTime(2026, 1, 2, 10), value: 98),
        SpotReading(time: DateTime(2026, 1, 2, 6), value: 96),
      ],
    );
    expect(day.heartReadings, [
      SpotReading(time: DateTime(2026, 1, 2, 0, 5), value: 60),
      SpotReading(time: DateTime(2026, 1, 2, 0, 7), value: 65),
      SpotReading(time: DateTime(2026, 1, 2, 0, 15), value: 70),
    ]);
    expect(day.stressReadings, [
      SpotReading(time: DateTime(2026, 1, 2, 0, 30), value: 20),
      SpotReading(time: DateTime(2026, 1, 2, 1, 30), value: 40),
    ]);
    expect(day.oxygenReadings.map((reading) => reading.value), [96, 98]);
    expect(day.pressureReadings, [
      SpotReading(time: DateTime(2026, 1, 2, 8), value: 110, second: 70),
      SpotReading(time: DateTime(2026, 1, 2, 9), value: 120, second: 80),
    ]);
    expect([day.heartLow, day.heartAverage, day.heartHigh], [60, 65, 70]);
  });

  test('keeps timed readings through save and load', () async {
    final today = DateTime.now();
    final noon = DateTime(today.year, today.month, today.day, 12);
    when(
      () => protocol.readHeartRate(daysAgo: 0),
    ).thenAnswer((_) async => [0, 55]);
    when(() => protocol.readSpot(kind: SpotKind.pressure)).thenAnswer(
      (_) async => [SpotReading(time: noon, value: 118, second: 76)],
    );
    await repository.sync();

    final day = repository.readSaved().single;
    expect(day.heartReadings.single.value, 55);
    expect(day.heartReadings.single.time.minute, 5);
    expect(day.pressureReadings, [
      SpotReading(time: noon, value: 118, second: 76),
    ]);
    expect(day.oxygenReadings, isEmpty);
  });

  test('loads saved days that predate timed readings', () {
    preferences.values['health.days'] =
        '[{"date":"2026-01-02T00:00:00.000","steps":9}]';
    final day = repository.readSaved().single;
    expect(day.steps, 9);
    expect(day.heartReadings, isEmpty);
    expect(day.pressureReadings, isEmpty);
  });

  test('ignores saved days with malformed readings', () {
    preferences.values['health.days'] =
        '[{"date":"2026-01-02T00:00:00.000","heartReadings":"bad"}]';
    expect(repository.readSaved(), isEmpty);
  });

  test('reads bedtime and waking across midnight, ignoring awake edges', () {
    final day = HealthRepositoryImpl.summarise(
      date: DateTime(2026, 1, 2),
      activity: null,
      heart: null,
      sleep: const [
        SleepSegment(stage: SleepStage.awake, start: 1400, minutes: 20),
        SleepSegment(stage: SleepStage.light, start: 1420, minutes: 60),
        SleepSegment(stage: SleepStage.deep, start: 40, minutes: 300),
        SleepSegment(stage: SleepStage.rem, start: 340, minutes: 90),
        SleepSegment(stage: SleepStage.awake, start: 430, minutes: 15),
      ],
    );
    expect(day.sleepStart, 1420);
    expect(day.sleepEnd, 430);
    expect(day.sleepMinutes, 450);
  });

  test('has no bedtime without sleep', () {
    final day = HealthRepositoryImpl.summarise(
      date: DateTime(2026, 1, 2),
      activity: null,
      heart: null,
      sleep: const [
        SleepSegment(stage: SleepStage.awake, start: 0, minutes: 20),
      ],
    );
    expect([day.sleepStart, day.sleepEnd], [null, null]);
  });

  test('fails when the watch sends nothing', () async {
    expect((await repository.sync()).isLeft(), isTrue);
    expect(repository.readSaved(), isEmpty);
  });

  group('edits and deletions', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    void watchSays({int steps = 5000, int calories = 100, int ago = 0}) =>
        when(() => protocol.readActivity(daysAgo: ago)).thenAnswer(
          (_) async => ActivityTotals(
            steps: steps,
            distanceMeters: 4000,
            calories: calories,
          ),
        );

    Future<void> seed() async {
      watchSays();
      watchSays(steps: 3000, calories: 80, ago: 1);
      expect((await repository.sync()).isRight(), isTrue);
    }

    HealthDay saved(DateTime date) =>
        repository.readSaved().firstWhere((day) => day.date == date);

    test('an edited section survives the next sync', () async {
      await seed();
      final result = await repository.editSection(
        day: HealthDay(date: today, steps: 9000, distanceMeters: 7000),
        section: HealthSection.steps,
      );
      expect(result.isRight(), isTrue);
      watchSays(steps: 6000, calories: 150);
      await repository.sync();

      final day = saved(today);
      expect([day.steps, day.distanceMeters], [9000, 7000]);
      expect(day.calories, 150);
    });

    test('a deleted section stays cleared after a sync', () async {
      await seed();
      await repository.deleteSection(date: today, section: HealthSection.steps);
      expect(saved(today).steps, isNull);
      watchSays(steps: 7000, calories: 120);
      await repository.sync();

      final day = saved(today);
      expect([day.steps, day.distanceMeters], [null, null]);
      expect(day.calories, 120);
    });

    test('a deleted day does not come back after a sync', () async {
      await seed();
      await repository.deleteDay(date: yesterday);
      watchSays(steps: 3500, ago: 1);
      await repository.sync();

      expect(repository.readSaved().map((day) => day.date), [today]);
    });

    test('a deleted day keeps the other days and refuses its own', () async {
      await seed();
      await repository.deleteDay(date: today);
      watchSays(steps: 9999);
      expect((await repository.sync()).isRight(), isTrue);

      expect(repository.readSaved().single.date, yesterday);
    });

    test('edits are kept by a new repository on the same storage', () async {
      await seed();
      await repository.editSection(
        day: HealthDay(date: today, calories: 999),
        section: HealthSection.calories,
      );
      await repository.deleteDay(date: yesterday);
      final later = HealthRepositoryImpl(
        protocol: protocol,
        preferences: preferences,
      );
      watchSays(steps: 6100, calories: 150);
      watchSays(steps: 3100, ago: 1);
      await later.sync();

      expect(later.readSaved().single.calories, 999);
      expect(later.readSaved().single.steps, 6100);
    });

    test('editing heart replaces the timed readings for good', () async {
      when(
        () => protocol.readHeartRate(daysAgo: 0),
      ).thenAnswer((_) async => [60, 70, 80]);
      await repository.sync();
      expect(saved(today).heartReadings, hasLength(3));
      await repository.editSection(
        day: HealthDay(
          date: today,
          heartLow: 50,
          heartAverage: 65,
          heartHigh: 90,
        ),
        section: HealthSection.heart,
      );
      await repository.sync();

      final day = saved(today);
      expect([day.heartLow, day.heartAverage, day.heartHigh], [50, 65, 90]);
      expect(day.heartReadings, isEmpty);
    });

    test('clearing every section removes the day and keeps it gone', () async {
      await seed();
      for (final section in [HealthSection.steps, HealthSection.calories]) {
        await repository.deleteSection(date: yesterday, section: section);
      }
      watchSays(steps: 3300, calories: 90, ago: 1);
      await repository.sync();

      expect(repository.readSaved().map((day) => day.date), [today]);
    });

    test('editing a deleted day brings it back and keeps the edit', () async {
      await seed();
      await repository.deleteDay(date: today);
      await repository.editSection(
        day: HealthDay(date: today, steps: 123),
        section: HealthSection.steps,
      );
      watchSays(steps: 8000);
      await repository.sync();

      expect(saved(today).steps, 123);
    });

    test('an edit made during a sync is not lost', () async {
      await seed();
      watchSays(steps: 6000);
      await Future.wait([
        repository.sync(),
        repository.editSection(
          day: HealthDay(date: today, steps: 42),
          section: HealthSection.steps,
        ),
      ]);

      expect(saved(today).steps, 42);
    });

    test('announces edits and deletions to listeners', () async {
      await seed();
      final heard = <List<HealthDay>>[];
      final subscription = repository.changes.listen(heard.add);
      await repository.deleteDay(date: yesterday);
      await repository.editSection(
        day: HealthDay(date: today, steps: 1),
        section: HealthSection.steps,
      );
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(heard, hasLength(2));
      expect(heard.last.single.steps, 1);
    });

    test('keeps working when the stored edits are unreadable', () async {
      preferences.values[HealthRepositoryImpl.editsKey] = '{broken';
      await seed();

      expect(saved(today).steps, 5000);
    });
  });
}
