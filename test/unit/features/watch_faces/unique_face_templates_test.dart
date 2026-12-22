import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_dial_compiler.dart';
import 'package:ultima_companion/features/watch_faces/data/codecs/face_design_codec.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_info_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_template_category.dart';
import 'package:ultima_companion/features/watch_faces/presentation/rendering/face_design_renderer.dart';
import 'package:ultima_companion/features/watch_faces/presentation/templates/unique_face_templates.dart';

void main() {
  const capacity = 1572864;
  const templates = UniqueFaceTemplates.all;

  test('there are five unique, distinctly named faces', () {
    expect(templates, hasLength(5));
    expect({for (final template in templates) template.id}, hasLength(5));
    expect({
      for (final template in templates) template.design.name,
    }, hasLength(5));
    for (final template in templates) {
      expect(template.category, FaceTemplateCategory.unique);
      expect(template.id, startsWith('unique'));
    }
  });

  test('only live information is shown', () {
    for (final template in templates) {
      final design = template.design;
      for (final slot in [
        design.top,
        design.bottom,
        design.left,
        design.right,
      ]) {
        expect(
          slot.source.isLive || slot.source == FaceInfoSource.none,
          isTrue,
        );
      }
    }
  });

  test('every face survives encode and decode', () {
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

  testWidgets('every face compiles under the package capacity', (tester) async {
    await tester.runAsync(() async {
      for (final template in templates) {
        final pixels = await FaceDesignRenderer.render(
          design: template.design,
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
        expect(bytes.length, lessThan(capacity), reason: template.id);
      }
    });
  });
}
