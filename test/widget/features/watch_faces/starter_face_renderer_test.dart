import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/presentation/design/enums/watch_face_style.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_dial_compiler.dart';
import 'package:ultima_companion/features/watch_faces/presentation/rendering/starter_face_renderer.dart';

void main() {
  testWidgets('every starter face compiles into an E500 package', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final face in WatchFaceStyle.values) {
        final pixels = await StarterFaceRenderer.render(
          face: face,
          accent: Colors.orange,
          style: const TextStyle(),
        );

        final package = MoyoungDialCompiler.compile(
          backgroundRgba: pixels.background,
          digitRgba: pixels.digits,
          digitWidth: pixels.digitWidth,
          digitHeight: pixels.digitHeight,
          positions: pixels.positions,
          thumbnailRgba: pixels.thumbnail,
        );

        expect(
          ByteData.sublistView(package).getUint32(0),
          0x2300ffff,
          reason: face.name,
        );
      }
    });
  });
}
