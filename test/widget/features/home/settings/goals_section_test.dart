import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/sections/goals_section.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_controls_bloc.dart';

import '../../../helpers/test_app.dart';
import 'watch_section_harness.dart';

void main() {
  setUpAll(loadTestTranslations);

  Future<MockControls> pump(
    WidgetTester tester, {
    bool connected = true,
  }) async {
    final controls = await pumpSection(
      tester,
      section: const GoalsSettingsSection(),
      state: const WatchControlsState(
        ready: true,
        options: {
          WatchOption.dailyGoals: [8000, 500, 45],
          WatchOption.trainingDays: [1, 0x02],
        },
      ),
      connected: connected,
    );
    await tester.tap(find.byKey(const Key('settings_group_goals')));
    await tester.pumpAndSettle();
    return controls;
  }

  testWidgets('shows the goals and the training days note', (tester) async {
    await pump(tester);

    expect(find.text('Steps'), findsOneWidget);
    expect(find.text('Active minutes'), findsOneWidget);
    expect(find.text('Training days have their own goals'), findsOneWidget);
    expect(find.text('8000'), findsOneWidget);
  });

  testWidgets('typing a step goal saves it', (tester) async {
    final controls = await pump(tester);

    await tester.enterText(
      find.byKey(const Key('settings_goal_steps_input')),
      '9000',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    verify(
      () => controls.add(
        const WatchControlsOptionChanged(
          option: WatchOption.dailyGoals,
          values: [9000, 500, 45],
        ),
      ),
    ).called(1);
  });

  testWidgets('tapping Tuesday adds its bit to the training days', (
    tester,
  ) async {
    final controls = await pump(tester);

    await tester.tap(find.byKey(const Key('settings_goal_training_day_1')));

    verify(
      () => controls.add(
        const WatchControlsOptionChanged(
          option: WatchOption.trainingDays,
          values: [1, 0x06],
        ),
      ),
    ).called(1);
  });

  testWidgets('disconnected watch locks the chips', (tester) async {
    final controls = await pump(tester, connected: false);

    await tester.tap(find.byKey(const Key('settings_goal_training_day_1')));

    verifyNever(
      () => controls.add(any(that: isA<WatchControlsOptionChanged>())),
    );
  });
}
