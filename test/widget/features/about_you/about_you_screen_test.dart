import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/features/about_you/presentation/bloc/about_you_cubit.dart';
import 'package:ultima_companion/features/about_you/presentation/views/screens/about_you_screen.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';

import '../../../helpers/about_you_harness.dart';
import '../../helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  Future<void> pump(
    WidgetTester tester,
    AboutYouHarness harness, {
    Size size = const Size(400, 2400),
    double textScale = 1,
  }) async {
    final cubit = harness.cubit();
    addTearDown(cubit.close);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: BlocProvider<AboutYouCubit>.value(
          value: cubit,
          child: const AboutYouScreen(),
        ),
      ),
    );
    await cubit.load(sync: false);
    await tester.pumpAndSettle();
  }

  final today = DateTime.now();
  final history = [
    HealthDay(
      date: DateTime(today.year, today.month, today.day),
      steps: 4000,
      deepMinutes: 100,
      lightMinutes: 200,
      remMinutes: 60,
      heartLow: 55,
    ),
  ];

  testWidgets('with no history it shows no week card or daily energy', (
    tester,
  ) async {
    await pump(tester, AboutYouHarness());

    expect(find.byKey(const Key('about_week')), findsNothing);
    expect(find.text('At rest'), findsOneWidget);
    expect(find.text('Per day'), findsNothing);
    expect(find.text('195 bpm'), findsOneWidget);
    expect(find.byKey(const Key('about_step_goal_field')), findsNothing);
    expect(find.text('Guide only, not medical advice'), findsOneWidget);
  });

  testWidgets('shows the week, the goal and the zones', (tester) async {
    await pump(tester, AboutYouHarness(saved: history, goal: 8000));

    expect(find.text('40 min more walking'), findsOneWidget);
    expect(find.text('Bed 60 min earlier'), findsOneWidget);
    expect(find.text('Dizzy or faint? See a doctor'), findsOneWidget);
    expect(find.text('8,000 steps'), findsOneWidget);
    expect(find.text('<117'), findsOneWidget);
    expect(find.text('117–136'), findsOneWidget);
    expect(find.text('176+'), findsOneWidget);
  });

  testWidgets('under 18 hides adult-only figures', (tester) async {
    await pump(
      tester,
      AboutYouHarness(profile: const [150, 45, 14, 1], saved: history),
    );

    expect(find.text('At rest'), findsNothing);
    expect(find.text('Per day'), findsNothing);
    expect(find.byKey(const Key('about_row_heart')), findsNothing);
    expect(find.byKey(const Key('about_row_sleep')), findsOneWidget);
    expect(find.text('206 bpm'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    await pump(
      tester,
      AboutYouHarness(saved: history, goal: 8000),
      size: const Size(360, 640),
      textScale: 2,
    );

    for (var scroll = 0; scroll < 12; scroll++) {
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
