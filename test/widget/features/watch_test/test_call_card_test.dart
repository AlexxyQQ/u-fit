import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/features/watch_test/presentation/views/widgets/watch_test/widgets_exports.dart';

import '../../helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  testWidgets('call buttons are disabled until the watch is ready', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: const Scaffold(
          body: SingleChildScrollView(child: TestCallCard(enabled: false)),
        ),
      ),
    );

    for (final id in ['incoming', 'end', 'missed']) {
      final button = tester.widget<OutlinedButton>(
        find.byKey(Key('watch_test_${id}_call_button')),
      );
      expect(button.onPressed, isNull);
    }
    expect(find.bySemanticsLabel('Simulate incoming call'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
