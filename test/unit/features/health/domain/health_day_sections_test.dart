import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/health_records.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/domain/enums/health_section.dart';

void main() {
  final date = DateTime(2026, 12, 20);
  final reading = SpotReading(time: date, value: 60);
  final full = HealthDay(
    date: date,
    steps: 10,
    distanceMeters: 20,
    calories: 30,
    deepMinutes: 40,
    lightMinutes: 50,
    remMinutes: 60,
    awakeMinutes: 5,
    sleepStart: 1380,
    sleepEnd: 420,
    heartLow: 50,
    heartAverage: 70,
    heartHigh: 90,
    heartReadings: [reading],
    stressAverage: 33,
    stressReadings: [reading],
    systolic: 120,
    diastolic: 80,
    pressureReadings: [reading],
    oxygen: 97,
    oxygenReadings: [reading],
  );

  test('clearing a section leaves the others untouched', () {
    final cleared = full.takeSections(sections: {HealthSection.sleep});

    expect(cleared.sleepMinutes, 0);
    expect([cleared.deepMinutes, cleared.awakeMinutes], [null, null]);
    expect([cleared.sleepStart, cleared.sleepEnd], [null, null]);
    expect(cleared.steps, 10);
    expect(cleared.heartReadings, [reading]);
  });

  test('steps cover distance and heart covers its timed readings', () {
    final cleared = full.takeSections(
      sections: {HealthSection.steps, HealthSection.heart},
    );

    expect([cleared.steps, cleared.distanceMeters], [null, null]);
    expect(cleared.heartAverage, isNull);
    expect(cleared.heartReadings, isEmpty);
    expect(cleared.calories, 30);
  });

  test('taking a section copies it from the other day', () {
    final edited = full.takeSections(
      sections: {HealthSection.pressure},
      from: HealthDay(date: date, systolic: 130, diastolic: 85),
    );

    expect([edited.systolic, edited.diastolic], [130, 85]);
    expect(edited.pressureReadings, isEmpty);
    expect(edited.oxygen, 97);
  });

  test('a day has data until every section is cleared', () {
    expect(HealthDay(date: date).hasData, isFalse);
    expect(HealthDay(date: date, calories: 1).hasData, isTrue);
    expect(
      full.takeSections(sections: HealthSection.values.toSet()).hasData,
      isFalse,
    );
  });
}
