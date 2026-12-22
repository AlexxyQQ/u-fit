import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_dial_compiler.dart';
import 'package:ultima_companion/features/watch_faces/data/codecs/face_design_codec.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_info_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_template_category.dart';
import 'package:ultima_companion/features/watch_faces/presentation/rendering/face_design_renderer.dart';
import 'package:ultima_companion/features/watch_faces/presentation/templates/digital_face_templates.dart';

void main() {
  const capacity = 1572864;
  const templates = DigitalFaceTemplates.all;

  test('there are five digital templates with unique ids', () {
    expect(templates, hasLength(5));
    expect({for (final t in templates) t.id}, hasLength(5));
    for (final template in templates) {
      expect(template.category, FaceTemplateCategory.digital);
      expect(template.id, startsWith('digital'));
    }
  });

  test('only live sources are used and at least three faces show data', () {
    for (final template in templates) {
      final design = template.design;
      for (final slot in [
        design.top,
        design.bottom,
        design.left,
        design.right,
      ]) {
        expect(
          slot.source == FaceInfoSource.none || slot.source.isLive,
          isTrue,
          reason: template.id,
        );
        expect(slot.source, isNot(FaceInfoSource.sleep));
        expect(slot.source, isNot(FaceInfoSource.weather));
      }
    }
    expect(
      templates.where((t) => t.design.top.source.isLive).length,
      greaterThanOrEqualTo(3),
    );
  });

  test('each survives encode and decode unchanged', () {
    for (final template in templates) {
      final json =
          jsonDecode(
                jsonEncode(FaceDesignCodec.encode(design: template.design)),
              )
              as Map<String, dynamic>;
      expect(
        FaceDesignCodec.decode(json: json),
        template.design,
        reason: template.id,
      );
    }
  });

  testWidgets('each compiles under the package capacity', (tester) async {
    await tester.runAsync(() async {
      for (final FaceDesign design in [for (final t in templates) t.design]) {
        final pixels = await FaceDesignRenderer.render(
          design: design,
          accent: const Color(0xffd7e22d),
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
        expect(bytes.length, lessThan(capacity), reason: design.name);
      }
    });
  });
}
