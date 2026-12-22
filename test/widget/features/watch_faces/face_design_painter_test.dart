import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_live_data.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_time.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_box.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_info_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_ring_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_time_layout.dart';
import 'package:ultima_companion/features/watch_faces/presentation/enums/face_live_part.dart';
import 'package:ultima_companion/features/watch_faces/presentation/rendering/face_design_painter.dart';

void main() {
  const side = 120;

  Future<Uint8List> paint({
    required FaceDesign design,
    FaceLiveData? live,
    bool digits = true,
  }) async {
    final recorder = ui.PictureRecorder();
    FaceDesignPainter(
      design: design,
      accent: Colors.orange,
      live: live,
      digits: digits,
    ).paint(Canvas(recorder), const Size.square(side * 1.0));
    final image = await recorder.endRecording().toImage(side, side);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  final sample = FaceLiveData.sample;

  testWidgets('hands turn with the time', (tester) async {
    await tester.runAsync(() async {
      const design = FaceDesign();
      final a = await paint(design: design, live: sample);
      final b = await paint(
        design: design,
        live: sample.copyWith(now: DateTime(2026, 1, 1, 3, 40, 10)),
      );
      expect(a, isNot(b));
    });
  });

  testWidgets('info slots and rings follow the readings', (tester) async {
    await tester.runAsync(() async {
      final design = const FaceDesign().copyWith(
        ring1: const FaceDesign().ring1.copyWith(source: FaceRingSource.steps),
        left: const FaceDesign().left.copyWith(source: FaceInfoSource.heart),
      );
      final low = FaceLiveData(now: sample.now, steps: 500, heartRate: 60);
      final high = FaceLiveData(now: sample.now, steps: 9000, heartRate: 150);
      expect(
        await paint(design: design, live: low),
        isNot(await paint(design: design, live: high)),
      );
    });
  });

  testWidgets('the background pass leaves out what the watch draws', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final design = const FaceDesign().copyWith(
        ring1: const FaceDesign().ring1.copyWith(source: FaceRingSource.steps),
      );
      expect(
        FaceDesignPainter.liveParts(design: design),
        containsAll([
          FaceLivePart.time,
          FaceLivePart.hourHand,
          FaceLivePart.secHand,
          FaceLivePart.cap,
          FaceLivePart.top,
          FaceLivePart.bottom,
          FaceLivePart.ring1,
        ]),
      );
      final low = FaceLiveData(now: sample.now, steps: 500);
      final high = FaceLiveData(now: sample.now, steps: 9000);
      final later = sample.copyWith(now: DateTime(2026, 1, 1, 3, 40, 10));
      final base = await paint(design: design, live: low, digits: false);
      expect(await paint(design: design, live: high, digits: false), base);
      expect(await paint(design: design, live: later, digits: false), base);
    });
  });

  testWidgets('a hidden time paints no digits, colon or box', (tester) async {
    await tester.runAsync(() async {
      FaceDesign design({required FaceTimeLayout layout, double x = 0}) =>
          FaceDesign(
            time: FaceTime(layout: layout, x: x, box: FaceBox.pill),
          );
      final shown = await paint(design: design(layout: FaceTimeLayout.digits));
      final moved = await paint(
        design: design(layout: FaceTimeLayout.digits, x: 40),
      );
      expect(shown, isNot(moved));

      final hidden = await paint(design: design(layout: FaceTimeLayout.hidden));
      final hiddenMoved = await paint(
        design: design(layout: FaceTimeLayout.hidden, x: 40),
      );
      expect(hidden, hiddenMoved);
    });
  });
}
