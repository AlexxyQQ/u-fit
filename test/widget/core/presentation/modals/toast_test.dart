// ignore_for_file: avoid_hardcoded_strings_in_widgets
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/presentation/presentation_exports.dart';

void main() {
  const anchor = Key('anchor');

  Future<void> pump(WidgetTester tester, Widget body) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(body: body),
    ),
  );

  testWidgets('an error toast shows its mark and runs its action', (
    tester,
  ) async {
    var retried = 0;
    await pump(tester, const SizedBox(key: anchor));

    ModalService.showToast(
      context: tester.element(find.byKey(anchor)),
      message: 'Not sent',
      tone: StatusTone.error,
      actionLabel: 'Retry',
      onAction: () => retried++,
    );
    await tester.pumpAndSettle();

    expect(find.text('Not sent'), findsOneWidget);
    expect(find.byIcon(Icons.priority_high_rounded), findsOneWidget);

    await tester.tap(find.byKey(const Key('app_toast_action')));
    await tester.pumpAndSettle();

    expect(retried, 1);
    expect(find.text('Not sent'), findsNothing);
  });

  testWidgets('a new toast replaces the one showing', (tester) async {
    await pump(tester, const SizedBox(key: anchor));
    final context = tester.element(find.byKey(anchor));

    ModalService.showToast(context: context, message: 'First');
    await tester.pumpAndSettle();
    ModalService.showToast(context: context, message: 'Second');
    await tester.pumpAndSettle();

    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);

    await tester.pump(ModalService.toastStay);
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
  });

  testWidgets('the error view offers one way out', (tester) async {
    var retried = 0;
    await pump(
      tester,
      StateView(
        identifier: 'watch_error',
        tone: StatusTone.error,
        title: 'Could not read your watch',
        message: 'Keep it close and try again.',
        actionLabel: 'Try again',
        onAction: () => retried++,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('watch_error')), findsOneWidget);
    expect(find.text('Could not read your watch'), findsOneWidget);

    await tester.tap(find.byKey(const Key('watch_error_action')));
    await tester.pumpAndSettle();
    expect(retried, 1);
  });
}
