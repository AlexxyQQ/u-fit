// ignore_for_file: avoid_hardcoded_strings_in_widgets
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/widgets_exports.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  testWidgets('group expands and collapses', (tester) async {
    await _pump(
      tester,
      const SettingsGroup(
        identifier: 'g',
        title: 'T',
        summary: 'S',
        children: [Text('inside')],
      ),
    );
    expect(find.text('inside'), findsNothing);
    await tester.tap(find.byKey(const Key('g')));
    await tester.pumpAndSettle();
    expect(find.text('inside'), findsOneWidget);
    await tester.tap(find.byKey(const Key('g')));
    await tester.pumpAndSettle();
    expect(find.text('inside'), findsNothing);
  });

  testWidgets('seg control selects and disables', (tester) async {
    var value = 'a';
    Widget build({required bool enabled}) => SettingsSegControl<String>(
      identifier: 'seg',
      options: const [(value: 'a', label: 'A'), (value: 'b', label: 'B')],
      selected: value,
      onChanged: enabled ? (v) => value = v : null,
    );
    await _pump(tester, build(enabled: true));
    await tester.tap(find.byKey(const Key('seg_1')));
    expect(value, 'b');
    value = 'a';
    await _pump(tester, build(enabled: false));
    await tester.tap(find.byKey(const Key('seg_1')));
    expect(value, 'a');
  });

  testWidgets('switch row toggles', (tester) async {
    bool? seen;
    await _pump(
      tester,
      SettingsSwitchRow(
        identifier: 'sw',
        title: 'Title',
        detail: 'Detail',
        value: false,
        onChanged: (v) => seen = v,
      ),
    );
    await tester.tap(find.byKey(const Key('sw')));
    expect(seen, isTrue);
  });

  testWidgets('picker returns the chosen value', (tester) async {
    String? picked;
    await _pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: const Key('open'),
          onPressed: () async => picked = await showSettingsPicker<String>(
            context: context,
            title: 'Pick',
            options: const [(value: 'x', label: 'X'), (value: 'y', label: 'Y')],
            selected: 'x',
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings_picker_option_1')));
    await tester.pumpAndSettle();
    expect(picked, 'y');
  });
}
