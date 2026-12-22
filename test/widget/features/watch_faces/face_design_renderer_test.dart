import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_dial_compiler.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/custom_face_pixels.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_background.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_hand.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_ring.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_text.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_time.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_box.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_fill.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_hand_shape.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_info_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_ring_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_time_layout.dart';
import 'package:ultima_companion/features/watch_faces/presentation/rendering/face_design_renderer.dart';

import '../../../helpers/moyoung_face_package_parser.dart';

const FaceHand _noHand = FaceHand(
  length: 40,
  width: 4,
  shape: FaceHandShape.none,
);

const FaceDesign _timeOnly = FaceDesign(
  top: FaceText(),
  bottom: FaceText(),
  hourHand: _noHand,
  minHand: _noHand,
  secHand: _noHand,
  capSize: 0,
);

void main() {
  const capacity = 1572864;

  Future<(CustomFacePixels, Uint8List)> build(FaceDesign design) async {
    final pixels = await FaceDesignRenderer.render(
      design: design,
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
    return (pixels, bytes);
  }

  void expectSendable(CustomFacePixels pixels) {
    expect(pixels.positions, hasLength(4));
    for (final position in pixels.positions) {
      expect(position.x, inInclusiveRange(0, 466 - pixels.digitWidth));
      expect(position.y, inInclusiveRange(0, 466 - pixels.digitHeight));
    }
    expect(pixels.background, hasLength(466 * 466 * 4));
    expect(pixels.thumbnail, hasLength(280 * 280 * 4));
    expect(pixels.digits, hasLength(10));
    for (final digit in pixels.digits) {
      expect(digit, hasLength(pixels.digitWidth * pixels.digitHeight * 4));
    }
    expect(
      MoyoungDialCompiler.compile(
        backgroundRgba: pixels.background,
        digitRgba: pixels.digits,
        digitWidth: pixels.digitWidth,
        digitHeight: pixels.digitHeight,
        positions: pixels.positions,
        thumbnailRgba: pixels.thumbnail,
      ),
      isNotEmpty,
    );
  }

  testWidgets('a side by side design compiles', (tester) async {
    await tester.runAsync(() async {
      final pixels = await FaceDesignRenderer.render(
        design: const FaceDesign(time: FaceTime(box: FaceBox.pill)),
        accent: Colors.orange,
      );
      expectSendable(pixels);
      expect(pixels.positions[0].y, pixels.positions[3].y);
      expect(pixels.positions[2].x, greaterThan(pixels.positions[1].x));
    });
  });

  testWidgets('the largest time pushed off the dial stays inside', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final layout in FaceTimeLayout.values) {
        final pixels = await FaceDesignRenderer.render(
          design: FaceDesign(
            time: FaceTime(
              layout: layout,
              size: 80,
              spacing: 12,
              x: 80,
              y: -80,
            ),
          ),
          accent: Colors.orange,
        );
        expectSendable(pixels);
      }
    });
  });

  testWidgets('a hidden time still sends four transparent digits', (
    tester,
  ) async {
    await tester.runAsync(() async {
      FaceDesign hidden({double x = 0}) => _timeOnly.copyWith(
        time: FaceTime(layout: FaceTimeLayout.hidden, box: FaceBox.pill, x: x),
      );
      final (pixels, bytes) = await build(hidden());
      expectSendable(pixels);
      expect(pixels.digitWidth, 8);
      expect(pixels.digitHeight, 8);
      for (final digit in pixels.digits) {
        expect(digit.every((byte) => byte == 0), isTrue);
      }
      final package = MoYoungFacePackage.parse(bytes);
      expect(package.records.map((r) => r.type), [0x02]);
      expect(package.recordsOf(0x02).single.points, hasLength(4));

      final (moved, _) = await build(hidden(x: 40));
      expect(moved.background, pixels.background);
    });
  });

  testWidgets('a stacked photo design draws the photo', (tester) async {
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(const Color(0xff00ff00), BlendMode.src);
      final image = await recorder.endRecording().toImage(8, 8);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      final pixels = await FaceDesignRenderer.render(
        design: FaceDesign(
          background: FaceBackground(
            fill: FaceFill.photo,
            dim: 0,
            photo: Uint8List.sublistView(png!),
          ),
          time: const FaceTime(layout: FaceTimeLayout.stacked),
        ),
        accent: Colors.orange,
      );
      expectSendable(pixels);
      const clear = (120 * 466 + 120) * 4;
      expect(pixels.background.sublist(clear, clear + 3), [0, 255, 0]);
    });
  });

  testWidgets('a time only design has no live elements', (tester) async {
    await tester.runAsync(() async {
      final (pixels, bytes) = await build(_timeOnly);
      expect(pixels.elements, isEmpty);
      expect(MoYoungFacePackage.parse(bytes).records.map((r) => r.type), [
        0x02,
      ]);
    });
  });

  testWidgets('every live kind becomes its record in draw order', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final (pixels, bytes) = await build(
        _timeOnly.copyWith(
          ring1: const FaceRing(radius: 84, source: FaceRingSource.steps),
          ring2: const FaceRing(radius: 72, source: FaceRingSource.calories),
          top: const FaceText(source: FaceInfoSource.steps, y: -48),
          bottom: const FaceText(source: FaceInfoSource.heart, y: 46),
          left: const FaceText(source: FaceInfoSource.calories, x: -48),
          right: const FaceText(source: FaceInfoSource.distance, x: 48),
          hourHand: const FaceHand(length: 44, width: 7),
          minHand: const FaceHand(length: 66, width: 5),
          secHand: const FaceHand(length: 76, width: 2, tail: 18),
          capSize: 5,
        ),
      );
      final package = MoYoungFacePackage.parse(bytes);
      expect(package.records.map((r) => r.type), [
        0x02,
        0x12,
        0x12,
        0x07,
        0x06,
        0x09,
        0x08,
        0x0a,
        0x0a,
        0x0a,
        0x00,
      ]);
      expect(package.records[1].selector, 0);
      expect(package.records[2].selector, 2);
      expect(package.records[1].count, 11);
      expect(package.recordsOf(0x0a).map((r) => r.selector), [0, 1, 2]);
      expect(package.recordsOf(0x08).single.images, hasLength(1));
      expect(
        package.recordsOf(0x00).single.points.single,
        const Point(220, 220),
      );
      expect(pixels.elements, hasLength(10));
      expect(bytes.length, lessThan(capacity));
    });
  });

  testWidgets('dates and the battery use their own records', (tester) async {
    await tester.runAsync(() async {
      final (_, bytes) = await build(
        _timeOnly.copyWith(
          ring1: const FaceRing(radius: 84, source: FaceRingSource.battery),
          top: const FaceText(source: FaceInfoSource.date, y: -48),
          bottom: const FaceText(source: FaceInfoSource.month, y: 46),
          left: const FaceText(source: FaceInfoSource.battery, x: -48),
        ),
      );
      final package = MoYoungFacePackage.parse(bytes);
      expect(package.records.map((r) => r.type), [
        0x02,
        0x12,
        0x04,
        0x0d,
        0x0d,
        0x0e,
        0x15,
      ]);
      expect(package.records[1].selector, 6);
      expect(package.recordsOf(0x04).single.images, hasLength(7));
      expect(package.recordsOf(0x0e).single.images, hasLength(12));
    });
  });

  testWidgets('sources without a record and the seconds ring stay off', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final (pixels, _) = await build(
        _timeOnly.copyWith(
          ring1: const FaceRing(radius: 84, source: FaceRingSource.seconds),
          top: const FaceText(source: FaceInfoSource.sleep, y: -48),
          bottom: const FaceText(source: FaceInfoSource.weather, y: 46),
        ),
      );
      expect(pixels.elements, isEmpty);
    });
  });

  testWidgets('the background leaves out the live parts', (tester) async {
    await tester.runAsync(() async {
      Future<Uint8List> background(FaceDesign design) async =>
          (await FaceDesignRenderer.render(
            design: design,
            accent: Colors.orange,
          )).background;
      final base = _timeOnly.copyWith(
        ring1: const FaceRing(radius: 84, source: FaceRingSource.steps),
        top: const FaceText(source: FaceInfoSource.steps, y: -48, unit: false),
        hourHand: const FaceHand(length: 44, width: 7),
        capSize: 5,
      );
      final other = base.copyWith(
        ring1: const FaceRing(radius: 84, source: FaceRingSource.battery),
        top: const FaceText(source: FaceInfoSource.heart, y: -48, unit: false),
        hourHand: const FaceHand(length: 60, width: 7),
        capSize: 9,
      );
      expect(await background(other), await background(base));
      final baked = base.copyWith(
        top: const FaceText(source: FaceInfoSource.sleep, y: -48),
      );
      expect(await background(baked), isNot(await background(base)));
    });
  });

  testWidgets('a busy face fits the package capacity', (tester) async {
    await tester.runAsync(() async {
      final (_, bytes) = await build(
        _timeOnly.copyWith(
          ring1: const FaceRing(radius: 84, source: FaceRingSource.steps),
          ring2: const FaceRing(radius: 72, source: FaceRingSource.battery),
          top: const FaceText(source: FaceInfoSource.steps, y: -48, size: 20),
          bottom: const FaceText(source: FaceInfoSource.heart, y: 46, size: 20),
          left: const FaceText(source: FaceInfoSource.calories, x: -48),
          right: const FaceText(source: FaceInfoSource.distance, x: 48),
          hourHand: const FaceHand(length: 90, width: 14),
          minHand: const FaceHand(length: 100, width: 10),
          secHand: const FaceHand(length: 100, width: 4, tail: 30),
        ),
      );
      debugPrint('busy face package: ${bytes.length} bytes');
      expect(bytes.length, lessThan(capacity));
    });
  });
}
