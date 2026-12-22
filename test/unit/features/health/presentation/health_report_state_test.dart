import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/health_records.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/presentation/bloc/health_report_cubit.dart';
import 'package:ultima_companion/features/health/presentation/enums/health_metric.dart';
import 'package:ultima_companion/features/health/presentation/enums/report_sort.dart';

void main() {
  final today = DateTime(2026, 3, 11);
  HealthDay day({required int ago, int? steps}) => HealthDay(
    date: DateTime(today.year, today.month, today.day - ago),
    steps: steps,
  );
  HealthReportState build({
    List<HealthDay> days = const [],
    ReportSort sort = ReportSort.newest,
  }) => HealthReportState(
    metric: HealthMetric.steps,
    today: today,
    days: days,
    sort: sort,
  );

  group('week', () {
    test('lists today and the six days before it, newest first', () {
      final week = build().week;
      expect(week.map((day) => day.ago), [0, 1, 2, 3, 4, 5, 6]);
      expect(week.first.date, today);
      expect(week.last.date, DateTime(2026, 3, 5));
    });

    test('leaves days with no saved record empty rather than zero', () {
      final week = build(
        days: [day(ago: 1, steps: 6410), day(ago: 12, steps: 900)],
      ).week;
      expect(week[0].day, isNull);
      expect(week[1].day?.steps, 6410);
      expect(week.where((day) => day.day != null), hasLength(1));
    });

    test('a saved day with no steps has no value', () {
      final state = build(days: [day(ago: 0)]);
      expect(state.valueOf(state.week.first), isNull);
      expect(state.values, isEmpty);
    });
  });

  group('records', () {
    final days = [
      day(ago: 0, steps: 8420),
      day(ago: 1, steps: 6410),
      day(ago: 3, steps: 11230),
      day(ago: 5, steps: 6410),
    ];
    List<int> order(ReportSort sort) => [
      for (final record in build(days: days, sort: sort).records) record.ago,
    ];

    test('newest is today first', () {
      expect(order(ReportSort.newest), [0, 1, 2, 3, 4, 5, 6]);
    });

    test('oldest is the reverse', () {
      expect(order(ReportSort.oldest), [6, 5, 4, 3, 2, 1, 0]);
    });

    test('highest puts the biggest first and unread days last', () {
      expect(order(ReportSort.highest), [3, 0, 1, 5, 2, 4, 6]);
    });

    test('lowest puts the smallest first and unread days last', () {
      expect(order(ReportSort.lowest), [1, 5, 0, 3, 2, 4, 6]);
    });
  });

  group('todayReadings', () {
    final reading = SpotReading(time: DateTime(2026, 3, 11, 8), value: 70);

    HealthReportState heart({required List<HealthDay> days}) =>
        HealthReportState(metric: HealthMetric.heart, today: today, days: days);

    test('are the report readings of today', () {
      final state = heart(
        days: [
          HealthDay(date: today, heartReadings: [reading]),
          HealthDay(
            date: DateTime(2026, 3, 10),
            heartReadings: [SpotReading(time: DateTime(2026, 3, 10), value: 1)],
          ),
        ],
      );
      expect(state.todayReadings, [reading]);
    });

    test('are empty when today has no day', () {
      final state = heart(
        days: [
          HealthDay(date: DateTime(2026, 3, 10), heartReadings: [reading]),
        ],
      );
      expect(state.todayReadings, isEmpty);
    });
  });
}
