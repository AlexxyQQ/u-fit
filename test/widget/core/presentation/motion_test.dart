import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/presentation/motion/step_spin.dart';
import 'package:ultima_companion/core/presentation/motion/tactile.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/dashboard/hero_pedestal.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/dashboard/sonar_rings.dart';

Widget host(Widget child, {bool still = false}) => MaterialApp(
  builder: (context, home) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: still),
    child: home!,
  ),
  home: Center(child: child),
);

const block = ColoredBox(
  color: Colors.red,
  child: SizedBox.square(dimension: 40),
);

double scaleOf(WidgetTester tester) =>
    tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

void main() {
  testWidgets('tactile shrinks while pressed and returns on release', (
    tester,
  ) async {
    await tester.pumpWidget(host(const Tactile(child: block)));
    expect(scaleOf(tester), 1);

    final press = await tester.startGesture(
      tester.getCenter(find.byType(Tactile)),
    );
    await tester.pump();
    expect(scaleOf(tester), 0.95);

    await press.up();
    await tester.pump();
    expect(scaleOf(tester), 1);
  });

  testWidgets('tactile stays still with reduced motion', (tester) async {
    await tester.pumpWidget(host(const Tactile(child: block), still: true));
    final press = await tester.startGesture(
      tester.getCenter(find.byType(Tactile)),
    );
    await tester.pump();
    expect(scaleOf(tester), 1);
    await press.up();
  });

  testWidgets('step spin turns in twelve whole steps', (tester) async {
    await tester.pumpWidget(host(const StepSpin(child: Icon(Icons.sync))));
    double turns() => tester
        .widget<RotationTransition>(find.byType(RotationTransition))
        .turns
        .value;

    expect(turns(), 0);
    await tester.pump(const Duration(milliseconds: 100));
    expect((turns() * 12) % 1, closeTo(0, 1e-9));
    expect(turns(), greaterThan(0));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('step spin does not turn with reduced motion', (tester) async {
    await tester.pumpWidget(
      host(const StepSpin(child: Icon(Icons.sync)), still: true),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester
          .widget<RotationTransition>(find.byType(RotationTransition))
          .turns
          .value,
      0,
    );
  });

  testWidgets('sonar rings appear on a ping and fade out', (tester) async {
    Widget rings(int pings) => host(SonarRings(pings: pings));
    int visible() => tester
        .widgetList<Opacity>(find.byType(Opacity))
        .where((ring) => ring.opacity > 0)
        .length;

    await tester.pumpWidget(rings(0));
    expect(find.byType(Opacity), findsNothing);

    await tester.pumpWidget(rings(1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(visible(), 1);
    await tester.pump(const Duration(milliseconds: 200));
    expect(visible(), 2);
    await tester.pump(const Duration(seconds: 2));
    expect(visible(), 0);
  });

  testWidgets('sonar rings stay hidden with reduced motion', (tester) async {
    await tester.pumpWidget(host(const SonarRings(pings: 0), still: true));
    await tester.pumpWidget(host(const SonarRings(pings: 1), still: true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(Opacity), findsNothing);
  });

  testWidgets('pedestal breathes and settles when motion is reduced', (
    tester,
  ) async {
    double glow() => tester
        .widget<FadeTransition>(find.byType(FadeTransition).last)
        .opacity
        .value;

    await tester.pumpWidget(host(const HeroPedestal()));
    final start = glow();
    await tester.pump(const Duration(milliseconds: 1000));
    expect(glow(), isNot(start));
    await tester.pumpWidget(const SizedBox());

    await tester.pumpWidget(host(const HeroPedestal(), still: true));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(glow(), 1);
  });
}
