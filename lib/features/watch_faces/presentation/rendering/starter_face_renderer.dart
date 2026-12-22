import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/presentation/design/enums/watch_face_style.dart';
import '../../../../core/presentation/widgets/watch_dial_painter.dart';
import '../../domain/entities/custom_face_pixels.dart';

abstract final class StarterFaceRenderer {
  static const int _side = 466;
  static const int _thumbnailSide = 280;
  static const List<int> _thumbnailTime = [1, 0, 0, 9];

  static Future<CustomFacePixels> render({
    required WatchFaceStyle face,
    required Color accent,
    required TextStyle style,
  }) async {
    const scale = _side / 200;
    final height = (face.digitHeight * scale).round();
    final width = (height * 0.6).round();
    final gap = (width * 0.6).round();
    final left = (face.clock.dx * scale - (4 * width + gap) / 2).round();
    final top = (face.clock.dy * scale - height / 2).round();
    final positions = [
      for (final x in [0, width, 2 * width + gap, 3 * width + gap])
        Point(left + x, top),
    ];

    void background(Canvas canvas, int side) {
      canvas.drawColor(Colors.black, BlendMode.src);
      WatchDialPainter(
        face: face,
        time: DateTime(2000),
        accent: accent,
        style: style,
        still: true,
      ).paint(canvas, Size.square(side.toDouble()));
    }

    void digit(Canvas canvas, int value, Offset at) {
      final painter = TextPainter(
        text: TextSpan(
          text: '$value',
          style: style.copyWith(
            fontSize: height * 0.9,
            height: 1,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter
        ..paint(
          canvas,
          at + Offset(width - painter.width, height - painter.height) / 2,
        )
        ..dispose();
    }

    return CustomFacePixels(
      background: await pixels(
        width: _side,
        height: _side,
        draw: (canvas) => background(canvas, _side),
      ),
      digits: [
        for (var value = 0; value < 10; value++)
          await pixels(
            width: width,
            height: height,
            draw: (canvas) => digit(canvas, value, Offset.zero),
          ),
      ],
      digitWidth: width,
      digitHeight: height,
      positions: positions,
      thumbnail: await pixels(
        width: _thumbnailSide,
        height: _thumbnailSide,
        draw: (canvas) {
          background(canvas, _thumbnailSide);
          canvas.scale(_thumbnailSide / _side);
          for (var i = 0; i < positions.length; i++) {
            digit(
              canvas,
              _thumbnailTime[i],
              Offset(positions[i].x.toDouble(), positions[i].y.toDouble()),
            );
          }
        },
      ),
    );
  }

  static Future<Uint8List> pixels({
    required int width,
    required int height,
    required void Function(Canvas canvas) draw,
  }) async {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder));
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    picture.dispose();
    image.dispose();
    return data!.buffer.asUint8List();
  }
}
