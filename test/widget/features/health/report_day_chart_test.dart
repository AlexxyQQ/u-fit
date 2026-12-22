import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/health_records.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/presentation/bloc/health_report_cubit.dart';
import 'package:ultima_companion/features/health/presentation/enums/health_metric.dart';
import 'package:ultima_companion/features/health/presentation/views/widgets/report/widgets_exports.dart';

import '../../helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  final today = HealthReportState.midnight(DateTime.now());

  List<SpotReading> spots({int count = 5, int second = 0}) => [
    for (var i = 0; i < count; i++)
      SpotReading(
        time: today.add(Duration(minutes: 10 + i * 20)),
        value: 60 + i,
        second: second,
      ),
  ];

  HealthReportState stateOf({
    HealthMetric metric = HealthMetric.heart,
    List<SpotReading> readings = const [],
  }) => HealthReportState(
    metric: metric,
    today: today,
    days: [
      HealthDay(
        date: today,
        heartReadings: readings,
        pressureReadings: readings,
      ),
    ],
  );

  Future<void> pump(
    WidgetTester tester, {
    required HealthReportState state,
    double width = 400,
    double textScale = 1,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: ReportDayChart(state: state),
          ),
        ),
      ),
    );
  }

  testWidgets('draws readings with summary, latest value and count', (
    tester,
  ) async {
    await pump(tester, state: stateOf(readings: spots()));
    expect(find.byKey(const Key('health_day_chart')), findsOneWidget);
    expect(find.text('64 bpm'), findsOneWidget);
    expect(find.text('5 readings today'), findsOneWidget);
    expect(find.text('06:00'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Today, 5 readings. Lowest 60 bpm, highest 64 bpm, latest 64 bpm.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('hides when there are no readings', (tester) async {
    await pump(tester, state: stateOf());
    expect(find.byKey(const Key('health_day_chart')), findsNothing);
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('blood pressure draws the diastolic series', (tester) async {
    await pump(
      tester,
      state: stateOf(metric: HealthMetric.bp, readings: spots(second: 80)),
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('health_day_chart')), findsOneWidget);
  });

  testWidgets('many readings drop the dots without throwing', (tester) async {
    await pump(tester, state: stateOf(readings: spots(count: 70)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('large text on a narrow screen does not overflow', (
    tester,
  ) async {
    await pump(
      tester,
      state: stateOf(readings: spots()),
      width: 320,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
