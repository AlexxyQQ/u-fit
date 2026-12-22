import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_contact.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/sections/contacts_section.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_controls_bloc.dart';

import '../../../helpers/test_app.dart';
import 'watch_section_harness.dart';

void main() {
  setUpAll(loadTestTranslations);

  const mum = WatchContact(id: 2, name: 'Mum', number: '+977 9800000000');

  Future<MockControls> pump(
    WidgetTester tester, {
    bool connected = true,
  }) async {
    final controls = await pumpSection(
      tester,
      section: const ContactsSettingsSection(),
      state: const WatchControlsState(ready: true, contacts: [mum]),
      connected: connected,
    );
    await tester.tap(find.byKey(const Key('settings_group_contacts')));
    await tester.pumpAndSettle();
    return controls;
  }

  testWidgets('lists contacts with the foot note', (tester) async {
    await pump(tester);

    expect(find.text('Mum'), findsOneWidget);
    expect(find.text('+977 9800000000'), findsOneWidget);
    expect(find.text('Sent to your watch as you save them.'), findsOneWidget);
  });

  testWidgets('adding saves into the first free slot', (tester) async {
    final controls = await pump(tester);

    await tester.tap(find.text('Add contact'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('settings_contact_name')),
      'Sam',
    );
    await tester.enterText(
      find.byKey(const Key('settings_contact_number')),
      '9811',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('settings_contact_save')));
    await tester.pumpAndSettle();

    verify(
      () => controls.add(
        const WatchControlsContactSaved(
          WatchContact(id: 0, name: 'Sam', number: '9811'),
        ),
      ),
    ).called(1);
  });

  testWidgets('editing offers remove and sends it', (tester) async {
    final controls = await pump(tester);

    await tester.tap(find.byKey(const Key('settings_contact_2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove contact'));
    await tester.pumpAndSettle();

    verify(() => controls.add(const WatchControlsContactDeleted(2))).called(1);
  });

  testWidgets('disconnected watch disables add', (tester) async {
    await pump(tester, connected: false);

    await tester.tap(find.text('Add contact'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text('New contact'), findsNothing);
  });
}
