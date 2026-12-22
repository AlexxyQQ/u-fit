import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/sections/apps_section.dart';

import '../../../helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  testWidgets('lists the apps and export, all disabled', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: SingleChildScrollView(child: AppsSettingsSection()),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('settings_group_apps')));
    await tester.pumpAndSettle();

    expect(find.text('None linked'), findsOneWidget);
    expect(find.text('Strava'), findsOneWidget);
    expect(find.text('Health Connect'), findsOneWidget);
    for (final id in ['strava', 'apple', 'google', 'export']) {
      final button = tester.widget<OutlinedButton>(
        find.byKey(Key('settings_apps_$id')),
      );
      expect(button.onPressed, isNull);
    }
  });
}
