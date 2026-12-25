import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/distance_unit.dart';
import 'package:ultima_companion/features/exercise/domain/enums/pool_length.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/presentation/models/workout_edit_form.dart';

import '../../../../widget/helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  Workout workout(SportKind sport) => Workout(
    id: '1',
    sport: sport,
    startedAt: DateTime(2026, 12, 22, 8),
    seconds: 1500,
    meters: 5203,
    steps: 6000,
    calories: 300,
    saved: true,
    heartAverage: 150,
    heartHigh: 175,
    laps: 40,
    kilometreSplits: const [330, 300],
    mileSplits: const [500],
  );

  WorkoutEditForm form(SportKind sport, {DistanceUnit? unit}) =>
      WorkoutEditForm(
        workout: workout(sport),
        unit: unit ?? DistanceUnit.kilometres,
      );

  Map<String, int?> values(
    WorkoutEditForm form, {
    Map<String, int?> changes = const {},
  }) => {
    for (final field in form.fields) field.id: field.parse(field.initialText),
    ...changes,
  };

  List<String> ids(SportKind sport) => [
    for (final field in form(sport).fields) field.id,
  ];

  test('offers only what the sport records', () {
    expect(ids(SportKind.run), [
      'minutes',
      'seconds',
      'distance',
      'steps',
      'calories',
      'heartAverage',
      'heartHigh',
    ]);
    expect(ids(SportKind.swim), ['minutes', 'seconds', 'laps', 'calories']);
    expect(ids(SportKind.free), [
      'minutes',
      'seconds',
      'calories',
      'heartAverage',
      'heartHigh',
    ]);
  });

  test('editing only calories keeps distance and splits', () {
    final run = form(SportKind.run);
    final edited = run.apply(values(run, changes: {'calories': 280}));

    expect(edited.calories, 280);
    expect(edited.meters, 5203);
    expect(edited.kilometreSplits, const [330, 300]);
    expect(edited.mileSplits, const [500]);
  });

  test('changing time or distance clears splits that no longer fit', () {
    final run = form(SportKind.run);

    final slower = run.apply(values(run, changes: {'minutes': 30}));
    expect(slower.seconds, 1800);
    expect(slower.kilometreSplits, isEmpty);

    final longer = run.apply(values(run, changes: {'distance': 6000}));
    expect(longer.meters, 6000);
    expect(longer.mileSplits, isEmpty);
  });

  test('a swim takes its distance from the laps and the pool', () {
    final swim = form(SportKind.swim);
    final edited = swim.apply(values(swim, changes: {'laps': 20}));

    expect(edited.meters, 20 * PoolLength.short.meters);
  });

  test('distance is typed in miles when the watch uses miles', () {
    final run = form(SportKind.run, unit: DistanceUnit.miles);
    final field = run.distanceField;

    expect(field.initialText, '3.23');
    expect(field.parse('3'), 4828);
  });

  test('time must be at least one second', () {
    final run = form(SportKind.run);

    expect(
      run.check(values(run, changes: {'minutes': 0, 'seconds': 0})),
      isNotNull,
    );
    expect(run.check(values(run)), isNull);
  });

  test('heart rates come as a pair in order, or not at all', () {
    final run = form(SportKind.run);

    expect(run.check(values(run, changes: {'heartAverage': null})), isNotNull);
    expect(run.check(values(run, changes: {'heartHigh': 100})), isNotNull);
    expect(
      run.check(
        values(run, changes: {'heartAverage': null, 'heartHigh': null}),
      ),
      isNull,
    );
    final cleared = run.apply(
      values(run, changes: {'heartAverage': null, 'heartHigh': null}),
    );
    expect(cleared.hasHeart, isFalse);
  });
}
