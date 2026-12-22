import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/presentation/presentation_exports.dart';

void main() {
  Rect bounds(String data) => SvgPath.parse(data: data).getBounds();

  test('parses implicit repeats and compact numbers', () {
    final rect = bounds('M3 12h4l3-8 4 16 3-8h4');
    expect(rect.left, 3);
    expect(rect.right, 21);
    expect(rect.top, 4);
    expect(rect.bottom, 20);
  });

  test('reads numbers like -.5 and 1.4-1.4', () {
    final rect = bounds('M0 0l1.4-1.4-.5 2');
    expect(rect.left, 0);
    expect(rect.right, closeTo(1.4, 1e-5));
    expect(rect.top, closeTo(-1.4, 1e-5));
    expect(rect.bottom, closeTo(0.6, 1e-5));
  });

  test('draws a circle from two arcs', () {
    final rect = bounds(Glyphs.clock.split('M12').first);
    expect(rect.left, closeTo(3, 0.02));
    expect(rect.right, closeTo(21, 0.02));
    expect(rect.top, closeTo(3, 0.02));
    expect(rect.bottom, closeTo(21, 0.02));
  });

  test('closes subpaths and continues from the start point', () {
    final path = SvgPath.parse(data: 'M2 2h4v4zl2 0');
    expect(path.contains(const Offset(3, 3)), isTrue);
    expect(path.getBounds().right, 6);
  });

  test('handles smooth curves, quadratics and vertical moves', () {
    expect(bounds('M0 0C0 4 4 4 4 0S8-4 8 0Q10 4 12 0V10').bottom, 10);
  });

  test('every glyph parses within the 24 grid', () {
    for (final glyph in [
      Glyphs.steps,
      Glyphs.heart,
      Glyphs.pulse,
      Glyphs.flame,
      Glyphs.moon,
      Glyphs.oxygen,
      Glyphs.pressure,
      Glyphs.stress,
      Glyphs.route,
      Glyphs.target,
      Glyphs.up,
      Glyphs.down,
      Glyphs.average,
      Glyphs.check,
      Glyphs.find,
      Glyphs.bell,
      Glyphs.sun,
      Glyphs.camera,
      Glyphs.sync,
    ]) {
      final rect = bounds(glyph);
      expect(rect.isEmpty, isFalse);
      expect(
        const Rect.fromLTWH(-4, -4, 32, 32).expandToInclude(rect),
        const Rect.fromLTWH(-4, -4, 32, 32),
        reason: glyph,
      );
    }
  });

  test('rejects stray numbers', () {
    expect(() => SvgPath.parse(data: '5 5'), throwsFormatException);
  });
}
