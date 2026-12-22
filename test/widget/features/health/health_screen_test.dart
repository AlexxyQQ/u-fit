import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/presentation/presentation_exports.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/health_records.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/presentation/bloc/health_report_cubit.dart';
import 'package:ultima_companion/features/health/presentation/enums/health_metric.dart';
import 'package:ultima_companion/features/health/presentation/views/screens/health_screen.dart';
import 'package:ultima_companion/features/health/presentation/views/widgets/report/widgets_exports.dart';

import '../../helpers/dashboard_harness.dart';
import '../../helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  final today = HealthReportState.midnight(DateTime.now());
  HealthDay day({int ago = 0, int? steps = 8420}) => HealthDay(
    date: DateTime(today.year, today.month, today.day - ago),
    steps: steps,
    distanceMeters: 6100,
    calories: 412,
    deepMinutes: 75,
    lightMinutes: 240,
    remMinutes: 117,
    heartLow: 52,
    heartAverage: 71,
    heartHigh: 128,
    oxygen: 97,
    systolic: 124,
    diastolic: 76,
    stressAverage: 42,
  );

  Future<void> pump(
    WidgetTester tester, {
    List<HealthDay> saved = const [],
    int? goal,
    int? age,
    String metric = 'steps',
    Size size = const Size(400, 1600),
    double textScale = 1,
  }) async {
    final harness = DashboardHarness(saved: saved);
    if (goal != null) {
      when(() => harness.goal()).thenAnswer((_) async => Right(goal));
    }
    if (age != null) {
      when(
        () => harness.option(option: WatchOption.profile),
      ).thenAnswer((_) async => Right([170, 65, age, 0]));
    }
    final cubit = HealthReportCubit(
      metric: HealthMetric.parse(metric),
      getHistory: harness.history,
      syncHistory: harness.sync,
      readStepGoal: harness.goal,
      readOption: harness.option,
    );
    await cubit.sync();
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: BlocProvider<HealthReportCubit>.value(
          value: cubit,
          child: HealthScreen(metric: metric),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String shown(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('health_today_value'))).data!;

  testWidgets('an empty week shows dashes and opens nothing', (tester) async {
    await pump(tester);
    expect(shown(tester), '—');
    expect(find.byType(ActivityRing), findsNothing);
    expect(find.text('No readings in the last 7 days yet.'), findsOneWidget);
    expect(find.text('No reading'), findsOneWidget);
    await tester.tap(find.byKey(const Key('health_record_0')));
    await tester.pump();
    expect(find.byType(ReportStatGrid), findsNothing);
  });

  testWidgets('only estimated readings carry the estimate chip', (
    tester,
  ) async {
    await pump(tester, saved: [day()]);
    expect(find.byType(ReportEstimateChip), findsNothing);
    await pump(tester, metric: 'stress', saved: [day()]);
    expect(find.byType(ReportEstimateChip), findsOneWidget);
  });

  testWidgets('steps with a goal draw a ring and what is left', (tester) async {
    await pump(tester, saved: [day()], goal: 10000);
    expect(find.byType(ActivityRing), findsOneWidget);
    expect(shown(tester), '8,420');
    expect(find.text('of 10,000 steps'), findsOneWidget);
    expect(find.text('steps to go'), findsOneWidget);
    expect(find.text('1,580'), findsOneWidget);
    expect(find.text('Goal 10,000'), findsOneWidget);
    expect(find.byKey(const Key('health_record_0_met')), findsNothing);
  });

  testWidgets('a met goal is marked in the hero and the row', (tester) async {
    await pump(tester, saved: [day()], goal: 8000);
    expect(find.text('Goal met'), findsOneWidget);
    expect(find.byKey(const Key('health_record_0_met')), findsOneWidget);
  });

  testWidgets('steps without a goal show only the number', (tester) async {
    await pump(tester, saved: [day()]);
    expect(find.byType(ActivityRing), findsNothing);
    expect(shown(tester), '8,420');
    expect(find.text('steps to go'), findsNothing);
  });

  testWidgets('a row expands, and the sort chips reorder the rows', (
    tester,
  ) async {
    await pump(tester, saved: [day(), day(ago: 1, steps: 6410)], goal: 10000);
    Offset row(int ago) =>
        tester.getTopLeft(find.byKey(Key('health_record_$ago')));
    expect(row(0).dy, lessThan(row(1).dy));
    await tester.tap(find.byKey(const Key('health_record_1')));
    await tester.pump();
    expect(find.byKey(const Key('health_record_1_breakdown')), findsOneWidget);
    expect(find.text('64%'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('health_sort_lowest')));
    await tester.tap(find.byKey(const Key('health_sort_lowest')));
    await tester.pumpAndSettle();
    expect(row(1).dy, lessThan(row(0).dy));
    expect(find.byKey(const Key('health_record_1_breakdown')), findsOneWidget);
    await tester.tap(find.byKey(const Key('health_record_1')));
    await tester.pump();
    expect(find.byKey(const Key('health_record_1_breakdown')), findsNothing);
  });

  testWidgets('heart with an age shows the zone scale', (tester) async {
    await pump(tester, metric: 'heart', saved: [day()], age: 30);
    expect(shown(tester), '71');
    expect(find.byType(BandScale), findsOneWidget);
    expect(find.text('Z5'), findsOneWidget);
    expect(find.text('↓ 52'), findsOneWidget);
    expect(find.text('↑ 128'), findsOneWidget);
    expect(find.text('Usual 60–100'), findsOneWidget);
  });

  testWidgets('heart without an age shows low and high only', (tester) async {
    await pump(tester, metric: 'heart', saved: [day()]);
    expect(find.byType(BandScale), findsNothing);
    expect(find.text('52 bpm'), findsOneWidget);
    expect(find.text('128 bpm'), findsOneWidget);
    expect(find.text('Usual 60–100'), findsNothing);
  });

  testWidgets('sleep shows the goal pill and the stages', (tester) async {
    await pump(tester, metric: 'sleep', saved: [day()]);
    expect(shown(tester), '7 h 12 m');
    expect(find.widgetWithText(ReportGoalChip, 'Goal 7 h'), findsOneWidget);
    expect(find.text('1 h 15 m'), findsOneWidget);
    expect(find.text('REM'), findsOneWidget);
  });

  testWidgets('blood oxygen shows a usual chip and its one reading', (
    tester,
  ) async {
    await pump(tester, metric: 'spo2', saved: [day()]);
    expect(find.text('Usual'), findsOneWidget);
    expect(find.byType(BandScale), findsOneWidget);
    expect(find.text('97%'), findsWidgets);
    expect(find.text('Usual 95+'), findsWidgets);
    expect(find.byKey(const Key('health_estimate_chip')), findsOneWidget);
  });

  testWidgets('blood pressure scores systolic and diastolic apart', (
    tester,
  ) async {
    await pump(tester, metric: 'bp', saved: [day()]);
    expect(find.text('Raised'), findsWidgets);
    expect(find.text('Systolic · mmHg'), findsOneWidget);
    expect(find.text('Diastolic · mmHg'), findsOneWidget);
    expect(find.byType(BandScale), findsNWidgets(2));
    expect(find.text('124'), findsWidgets);
    expect(find.text('76'), findsWidgets);
  });

  testWidgets('stress draws the gauge and marks the current level', (
    tester,
  ) async {
    await pump(tester, metric: 'stress', saved: [day()]);
    expect(shown(tester), '42');
    expect(find.byKey(const Key('health_gauge')), findsOneWidget);
    expect(find.text('of 100'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('health_level_medium')),
        matching: find.byType(GlyphIcon),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('health_level_low')),
        matching: find.byType(GlyphIcon),
      ),
      findsNothing,
    );
  });

  testWidgets('every report fits a small phone at large text', (tester) async {
    for (final metric in HealthMetric.values) {
      for (final scale in [1.0, 2.0]) {
        await pump(
          tester,
          metric: metric.name,
          saved: [day()],
          goal: 8000,
          age: 30,
          size: const Size(360, 640),
          textScale: scale,
        );
        expect(tester.takeException(), isNull, reason: '$metric $scale');
        await tester.ensureVisible(find.byKey(const Key('health_record_0')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('health_record_0')));
        await tester.pump();
        expect(
          find.byKey(const Key('health_record_0_breakdown')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull, reason: '$metric $scale open');
      }
    }
  });

  testWidgets('today readings draw the day chart for heart only', (
    tester,
  ) async {
    final withReadings = HealthDay(
      date: today,
      steps: 10,
      heartAverage: 71,
      heartReadings: [
        SpotReading(time: today.add(const Duration(hours: 8)), value: 70),
        SpotReading(time: today.add(const Duration(hours: 9)), value: 80),
      ],
    );
    await pump(tester, metric: 'heart', saved: [withReadings]);
    expect(find.byKey(const Key('health_day_chart')), findsOneWidget);
    await pump(tester, saved: [withReadings]);
    expect(find.byKey(const Key('health_day_chart')), findsNothing);
  });
}
