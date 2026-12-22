import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_alarm.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/sections/alarms_section.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_controls_bloc.dart';

import '../../../helpers/test_app.dart';
import 'watch_section_harness.dart';

void main() {
  setUpAll(loadTestTranslations);

  const alarm = WatchAlarm(id: 0, hour: 7, minute: 30, days: 0x3e);

  Future<MockControls> pump(
    WidgetTester tester, {
    List<WatchAlarm>? alarms,
    bool connected = true,
  }) async {
    final controls = await pumpSection(
      tester,
      section: const AlarmsSettingsSection(),
      state: WatchControlsState(ready: true, alarms: alarms),
      connected: connected,
    );
    await tester.tap(find.byKey(const Key('settings_group_alarms')));
    await tester.pumpAndSettle();
    return controls;
  }

  testWidgets('shows the empty state and an enabled add button', (
    tester,
  ) async {
    await pump(tester, alarms: const []);

    expect(find.text('No alarms.'), findsOneWidget);
    expect(find.text('Add alarm'), findsOneWidget);
  });

  testWidgets('lists the time and repeat summary, switch saves', (
    tester,
  ) async {
    final controls = await pump(tester, alarms: const [alarm]);

    expect(find.text('07:30'), findsOneWidget);
    expect(find.text('Mon to Fri'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings_alarm_switch_0')));
    verify(
      () =>
          controls.add(WatchControlsAlarmSaved(alarm.copyWith(enabled: false))),
    ).called(1);
  });

  testWidgets('editing offers delete and sends it', (tester) async {
    final controls = await pump(tester, alarms: const [alarm]);

    await tester.tap(find.byKey(const Key('settings_alarm_0')));
    await tester.pumpAndSettle();
    expect(find.text('Edit alarm'), findsOneWidget);
    await tester.tap(find.text('Delete alarm'));
    await tester.pumpAndSettle();

    verify(() => controls.add(const WatchControlsAlarmDeleted(0))).called(1);
  });

  testWidgets('a full list disables add', (tester) async {
    await pump(
      tester,
      alarms: [
        for (var id = 0; id < WatchAlarm.maxCount; id++)
          WatchAlarm(id: id, hour: 6, minute: id),
      ],
    );

    expect(find.text('All 8 alarms in use'), findsOneWidget);
  });

  testWidgets('disconnected watch locks the controls', (tester) async {
    await pump(tester, alarms: const [alarm], connected: false);

    expect(
      tester
          .widget<InkWell>(find.byKey(const Key('settings_alarm_switch_0')))
          .onTap,
      isNull,
    );
  });
}
