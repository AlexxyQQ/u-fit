// ignore_for_file: avoid_hardcoded_strings_in_widgets
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/presentation/presentation_exports.dart';
import 'package:ultima_companion/features/onboarding/presentation/views/widgets/onboarding/bmi_card.dart';
import 'package:ultima_companion/features/phone_events/presentation/views/widgets/phone_events/notify_hero.dart';

import '../../helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(child: SizedBox(width: 300, child: child)),
      ),
    ),
  );

  testWidgets('band scale places the marker and its caption', (tester) async {
    await pump(
      tester,
      const BandScale(
        min: 0,
        max: 100,
        semanticLabel: 'scale',
        bands: [
          ScaleBand(upTo: 50, color: Colors.blue, label: 'Low'),
          ScaleBand(upTo: 100, color: Colors.red, label: 'High'),
        ],
        marks: [ScaleMark(value: 25, caption: '25')],
      ),
    );

    final scale = tester.getRect(find.byType(BandScale));
    final marker = tester.getRect(find.byKey(const Key('band_scale_mark_0')));
    expect(marker.center.dx, closeTo(scale.left + 75, 0.5));
    expect(tester.getCenter(find.text('25')).dx, closeTo(marker.center.dx, 1));
    expect(find.text('Low'), findsOneWidget);
  });

  testWidgets('option tile taps and reports selection', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pump(
      tester,
      OptionTile(
        identifier: 'tile',
        icon: Icons.bluetooth,
        tint: Colors.blue,
        title: 'Bluetooth',
        selected: true,
        semanticLabel: 'Bluetooth allowed',
        onTap: () => taps++,
      ),
    );

    await tester.tap(find.byKey(const Key('tile')));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.byKey(const Key('tile'))),
      isSemantics(
        label: 'Bluetooth allowed',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('bmi card shows bands to adults', (tester) async {
    await pump(tester, const BmiCard(heightCm: 170, weightKg: 90, age: 30));

    expect(find.byType(BandScale), findsOneWidget);
    expect(find.text('Very high'), findsWidgets);
    expect(find.text('Healthy weight: 54 to 71 kg'), findsOneWidget);
    expect(find.text('Lose 5%: 4.5 kg'), findsOneWidget);
    expect(find.text('See a doctor'), findsOneWidget);
  });

  testWidgets('bmi card shows only the number under 18', (tester) async {
    await pump(tester, const BmiCard(heightCm: 170, weightKg: 90, age: 12));

    expect(find.byType(BandScale), findsNothing);
    expect(find.byType(StatusMark), findsNothing);
    expect(
      find.text('BMI ranges differ under 18. Ask a doctor.'),
      findsOneWidget,
    );
  });

  testWidgets('warning mark is a triangle', (tester) async {
    await pump(tester, const StatusMark(tone: StatusTone.warning));

    expect(find.byIcon(Icons.warning_rounded), findsOneWidget);
  });

  testWidgets('shared widgets fit a narrow screen with large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pump(
      tester,
      const SingleChildScrollView(
        child: Column(
          children: [
            NotifyHero(messages: true, calls: false, senderOnly: false),
            BmiCard(heightCm: 170, weightKg: 90, age: 30),
            StatStrip(
              items: [
                StatItem(
                  icon: Icons.route,
                  value: '12.4 km',
                  label: 'Distance',
                  tint: Colors.blue,
                ),
              ],
            ),
            TagPill(label: 'Experimental', icon: Icons.science),
            IconNote(icon: Icons.lock, text: 'Health data stays on this phone'),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
