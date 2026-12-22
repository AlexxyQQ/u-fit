import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_dial_compiler.dart';
import 'package:ultima_companion/features/watch_faces/data/codecs/face_design_codec.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_info_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_template_category.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_time_layout.dart';
import 'package:ultima_companion/features/watch_faces/presentation/rendering/face_design_renderer.dart';
import 'package:ultima_companion/features/watch_faces/presentation/templates/analog_face_templates.dart';

void main() {
  const templates = AnalogFaceTemplates.all;

  test('five analog templates with unique ids', () {
    expect(templates, hasLength(5));
    expect({for (final t in templates) t.id}, hasLength(5));
    for (final t in templates) {
      expect(t.id, startsWith('analog'));
      expect(t.category, FaceTemplateCategory.analog);
      expect(t.design.time.layout, FaceTimeLayout.hidden);
    }
  });

  test('every info slot is live and at least two faces show live data', () {
    var withLiveData = 0;
    for (final t in templates) {
      final slots = [
        t.design.top,
        t.design.bottom,
        t.design.left,
        t.design.right,
      ];
      for (final slot in slots) {
        expect(
          slot.source == FaceInfoSource.none || slot.source.isLive,
          isTrue,
          reason: '${t.id} uses ${slot.source}',
        );
      }
      if (slots.any((slot) => slot.source != FaceInfoSource.none)) {
        withLiveData++;
      }
    }
    expect(withLiveData, greaterThanOrEqualTo(2));
  });

  test('each design survives the codec unchanged', () {
    for (final t in templates) {
      final decoded = FaceDesignCodec.decode(
        json: FaceDesignCodec.encode(design: t.design),
      );
      expect(decoded, t.design, reason: t.id);
    }
  });

  testWidgets('each design compiles under the package capacity', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final t in templates) {
        final pixels = await FaceDesignRenderer.render(
          design: t.design,
          accent: Colors.orange,
        );
        final bytes = MoyoungDialCompiler.compile(
          backgroundRgba: pixels.background,
          digitRgba: pixels.digits,
          digitWidth: pixels.digitWidth,
          digitHeight: pixels.digitHeight,
          positions: pixels.positions,
          thumbnailRgba: pixels.thumbnail,
          elements: pixels.elements,
        );
        expect(bytes.length, lessThan(1572864), reason: t.id);
      }
    });
  });
}
