// ignore_for_file: avoid_hardcoded_strings_in_widgets

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/presentation/presentation_exports.dart';

import '../../../helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  Future<void> pump(
    WidgetTester tester, {
    required ProgressFillStatus status,
    double progress = 0,
    VoidCallback? onPressed,
    VoidCallback? onCancel,
    TextDirection direction = TextDirection.ltr,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: 200,
              child: ProgressFillButton(
                identifier: 'demo_apply_button',
                label: 'Apply',
                progress: progress,
                status: status,
                onPressed: onPressed,
                onCancel: onCancel,
                cancelIdentifier: 'demo_cancel',
              ),
            ),
          ),
        ),
      ),
    ),
  );

  double fill(WidgetTester tester) => tester
      .widget<Align>(
        find.descendant(
          of: find.byKey(const Key('demo_apply_button')),
          matching: find.byType(Align),
        ),
      )
      .widthFactor!;

  testWidgets('fill follows the progress fraction', (tester) async {
    for (final value in [0.0, 0.5, 1.0]) {
      await pump(tester, status: ProgressFillStatus.busy, progress: value);
      await tester.pumpAndSettle();
      expect(fill(tester), value);
    }
  });

  testWidgets('shows the percentage while busy', (tester) async {
    await pump(tester, status: ProgressFillStatus.busy, progress: 0.42);
    await tester.pumpAndSettle();

    expect(find.text('Applying 42%'), findsWidgets);
  });

  testWidgets('idle shows the label and a tap fires', (tester) async {
    var taps = 0;
    await pump(
      tester,
      status: ProgressFillStatus.idle,
      onPressed: () => taps++,
    );
    await tester.tap(find.byKey(const Key('demo_apply_button')));

    expect(find.text('Apply'), findsWidgets);
    expect(taps, 1);
  });

  testWidgets('busy is not tappable and offers cancel', (tester) async {
    var taps = 0;
    var cancels = 0;
    await pump(
      tester,
      status: ProgressFillStatus.busy,
      progress: 0.3,
      onPressed: () => taps++,
      onCancel: () => cancels++,
    );
    await tester.tap(find.byKey(const Key('demo_apply_button')));
    await tester.tap(find.byKey(const Key('demo_cancel')));

    expect(taps, 0);
    expect(cancels, 1);
  });

  testWidgets('exposes label, value and identifier to semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, status: ProgressFillStatus.busy, progress: 0.47);
    await tester.pumpAndSettle();

    final node = tester.getSemantics(
      find.byKey(const Key('demo_apply_button')),
    );
    final data = node.getSemanticsData();
    expect(data.label, 'Apply');
    expect(data.value, 'Applying 40%');
    expect(data.identifier, 'demo_apply_button');
    handle.dispose();
  });

  testWidgets('a failed upload turns into a retry that works', (tester) async {
    var taps = 0;
    await pump(
      tester,
      status: ProgressFillStatus.busy,
      progress: 0.6,
      onPressed: () => taps++,
    );
    await pump(
      tester,
      status: ProgressFillStatus.failed,
      onPressed: () => taps++,
    );
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsWidgets);

    await tester.tap(find.byKey(const Key('demo_apply_button')));
    expect(taps, 1);
  });

  testWidgets('a stale failed status on first build stays idle', (
    tester,
  ) async {
    await pump(tester, status: ProgressFillStatus.failed, onPressed: () {});

    expect(find.text('Retry'), findsNothing);
    expect(find.text('Apply'), findsWidgets);
  });

  testWidgets('done shows applied then returns to the label', (tester) async {
    await pump(tester, status: ProgressFillStatus.busy, progress: 0.9);
    await pump(tester, status: ProgressFillStatus.done, onPressed: () {});
    await tester.pumpAndSettle();
    expect(find.text('Applied'), findsWidgets);

    await tester.pump(ProgressFillButton.doneHold);
    await tester.pumpAndSettle();
    expect(find.text('Apply'), findsWidgets);
  });

  testWidgets('fill starts at the leading edge in right-to-left', (
    tester,
  ) async {
    await pump(
      tester,
      status: ProgressFillStatus.busy,
      progress: 0.5,
      direction: TextDirection.rtl,
    );
    await tester.pumpAndSettle();

    final align = tester.widget<Align>(
      find.descendant(
        of: find.byKey(const Key('demo_apply_button')),
        matching: find.byType(Align),
      ),
    );
    expect(align.alignment, AlignmentDirectional.centerStart);
  });
}
