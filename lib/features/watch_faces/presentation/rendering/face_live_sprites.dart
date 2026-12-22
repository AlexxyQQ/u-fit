import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/services/watch_link/domain/entities/face_digit_font.dart';
import '../../../../core/services/watch_link/domain/entities/face_sprite.dart';
import '../../domain/entities/face_hand.dart';
import '../../domain/entities/face_ring.dart';
import '../../domain/enums/face_hand_shape.dart';
import '../../domain/enums/face_ring_look.dart';
import 'face_digit_layout.dart';
import 'starter_face_renderer.dart';

/// Pixel art for the parts the watch draws itself. The shapes repeat the
/// painter's geometry on a transparent canvas, because the painter always
/// paints an opaque background.
abstract final class FaceLiveSprites {
  static const double _unit = FaceDigitLayout.unit;
  static const int _centre = 233;

  static double measure({required String text, required TextStyle style}) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  static Future<FaceSprite> glyph({
    required String text,
    required int width,
    required int height,
    required TextStyle style,
  }) async => FaceSprite(
    rgba: await StarterFaceRenderer.pixels(
      width: width,
      height: height,
      draw: (canvas) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: TextDirection.ltr,
        )..layout();
        painter
          ..paint(
            canvas,
            Offset(width - painter.width, height - painter.height) / 2,
          )
          ..dispose();
      },
    ),
    width: width,
    height: height,
  );

  static int cell({required double value}) =>
      value.ceil().clamp(1, FaceDigitLayout.side);

  static Future<FaceDigitFont> font({required TextStyle style}) async {
    final width = cell(
      value: [
        for (var digit = 0; digit < 10; digit++)
          measure(text: '$digit', style: style),
      ].reduce(max),
    );
    final height = cell(value: style.fontSize!);
    return FaceDigitFont(
      glyphs: [
        for (var digit = 0; digit < 10; digit++)
          await glyph(
            text: '$digit',
            width: width,
            height: height,
            style: style,
          ),
      ],
    );
  }

  static Future<FaceSprite> _draw({
    required int width,
    required int height,
    required void Function(Canvas canvas) draw,
  }) async => FaceSprite(
    rgba: await StarterFaceRenderer.pixels(
      width: width,
      height: height,
      draw: draw,
    ),
    width: width,
    height: height,
  );

  /// Half the side of the square that holds [ring], in face pixels.
  static int ringHalf({required FaceRing ring}) =>
      min(_centre, ((ring.radius + ring.width / 2) * _unit).ceil() + 2);

  static Future<FaceSprite> progress({
    required FaceRing ring,
    required Color colour,
    required double share,
  }) {
    final half = ringHalf(ring: ring);
    return _draw(
      width: 2 * half,
      height: 2 * half,
      draw: (canvas) {
        final sweep = 2 * pi * share.clamp(0, 1);
        if (sweep <= 0) {
          return;
        }
        final box = Rect.fromCircle(
          center: Offset(half.toDouble(), half.toDouble()),
          radius: ring.radius * _unit,
        );
        final begin = (ring.start - 90) * pi / 180;
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = ring.width * _unit
          ..strokeCap = ring.look == FaceRingLook.round
              ? StrokeCap.round
              : StrokeCap.butt
          ..color = colour;
        if (ring.look != FaceRingLook.dashed) {
          canvas.drawArc(box, begin, sweep, false, paint);
          return;
        }
        for (var i = 0; i < (sweep * ring.radius / 8).round(); i++) {
          canvas.drawArc(
            box,
            begin + i * 8 / ring.radius,
            3 / ring.radius,
            false,
            paint,
          );
        }
      },
    );
  }

  /// A hand pointing straight up from the pivot, with the top-left corner of
  /// its sprite in face pixels.
  static Future<({FaceSprite sprite, Point<int> at})> hand({
    required FaceHand hand,
    required Color colour,
  }) async {
    const margin = 4;
    final half = hand.width / 2;
    final tip = -hand.length;
    final left = max(0, (_centre - half * _unit).floor() - margin);
    final right = min(
      FaceDigitLayout.side,
      (_centre + half * _unit).ceil() + margin,
    );
    final top = max(0, (_centre + (tip - half) * _unit).floor() - margin);
    final bottom = min(
      FaceDigitLayout.side,
      (_centre + max(0, hand.tail) * _unit).ceil() + margin,
    );
    final wide = tip * 0.7;
    final fill = Paint()..color = colour;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round
      ..color = colour;
    final look = hand.hollow ? outline : fill;
    Path polygon(List<Offset> points) => Path()..addPolygon(points, true);
    final sprite = await _draw(
      width: right - left,
      height: bottom - top,
      draw: (canvas) {
        canvas
          ..translate((_centre - left).toDouble(), (_centre - top).toDouble())
          ..scale(_unit);
        void disc() => canvas.drawCircle(Offset(0, tip), half, look);
        switch (hand.shape) {
          case FaceHandShape.baton:
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTRB(-half, tip, half, hand.tail),
                Radius.circular(min(half, hand.round)),
              ),
              look,
            );
          case FaceHandShape.needle:
            canvas.drawPath(
              polygon([
                Offset(0, tip),
                Offset(half, hand.tail),
                Offset(-half, hand.tail),
              ]),
              look,
            );
          case FaceHandShape.sword:
            canvas.drawPath(
              polygon([
                Offset(0, tip),
                Offset(half, wide),
                Offset(half / 2, hand.tail),
                Offset(-half / 2, hand.tail),
                Offset(-half, wide),
              ]),
              look,
            );
          case FaceHandShape.lollipop:
            canvas.drawLine(
              Offset(0, hand.tail),
              Offset(0, tip + half),
              Paint()
                ..color = colour
                ..strokeWidth = max(1, hand.width / 4)
                ..strokeCap = StrokeCap.round,
            );
            disc();
          case FaceHandShape.dot || FaceHandShape.number:
            // A number would turn with the hand, so only its disc is drawn.
            disc();
          case FaceHandShape.none:
            break;
        }
      },
    );
    return (sprite: sprite, at: Point(left, top));
  }

  static Future<({FaceSprite sprite, Point<int> at})> hub({
    required double radius,
    required Color colour,
  }) async {
    // The sprite must fit the face, whatever radius a saved design carries.
    final half = min(_centre, cell(value: radius * _unit) + 1);
    return (
      sprite: await _draw(
        width: 2 * half,
        height: 2 * half,
        draw: (canvas) => canvas.drawCircle(
          Offset(half.toDouble(), half.toDouble()),
          radius * _unit,
          Paint()..color = colour,
        ),
      ),
      at: Point(_centre - half, _centre - half),
    );
  }
}
