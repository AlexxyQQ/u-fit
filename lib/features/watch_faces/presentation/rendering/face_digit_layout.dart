import 'dart:math';

import 'package:flutter/material.dart';

import '../../domain/entities/face_design.dart';
import '../../domain/enums/face_font.dart';
import '../../domain/enums/face_time_layout.dart';
import '../../domain/enums/face_weight.dart';

class FaceDigitLayout {
  const FaceDigitLayout._({
    required this.digitWidth,
    required this.digitHeight,
    required this.positions,
    required this.bounds,
    required this.fontSize,
    required this.colon,
  });

  factory FaceDigitLayout.of({required FaceDesign design}) {
    final time = design.time;
    if (time.layout == FaceTimeLayout.hidden) {
      return _hidden;
    }
    final stacked = time.layout == FaceTimeLayout.stacked;
    final spacing = time.spacing * unit;
    var fontSize = time.size * unit;
    while (true) {
      final style = textStyle(
        font: time.font,
        weight: time.weight,
        size: fontSize,
        colour: Colors.white,
      );
      double measure(String text) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: TextDirection.ltr,
        )..layout();
        final width = painter.width;
        painter.dispose();
        return width;
      }

      final width = [
        for (var digit = 0; digit < 10; digit++) measure('$digit'),
      ].reduce(max).ceil().clamp(1, side);
      final height = fontSize.ceil().clamp(1, side);
      final colonWidth = stacked ? 0 : measure(':').ceil();
      final gap = spacing.round();
      final row = stacked ? 2 * width + gap : 4 * width + colonWidth + 4 * gap;
      final rowStep = (height * 0.96).round();
      final total = stacked ? rowStep + height : height;
      if ((row > side || total > side) && fontSize > 1) {
        fontSize *= 0.95;
        continue;
      }
      final left = ((100 + time.x) * unit - row / 2).round().clamp(
        0,
        side - row,
      );
      final top = ((100 + time.y) * unit - total / 2).round().clamp(
        0,
        side - total,
      );
      final second = left + width + gap;
      final colonLeft = second + width + gap;
      final third = colonLeft + colonWidth + gap;
      return FaceDigitLayout._(
        digitWidth: width,
        digitHeight: height,
        positions: stacked
            ? [
                Point(left, top),
                Point(second, top),
                Point(left, top + rowStep),
                Point(second, top + rowStep),
              ]
            : [
                Point(left, top),
                Point(second, top),
                Point(third, top),
                Point(third + width + gap, top),
              ],
        bounds: Rect.fromLTWH(
          left.toDouble(),
          top.toDouble(),
          row.toDouble(),
          total.toDouble(),
        ),
        fontSize: fontSize,
        colon: stacked
            ? null
            : Offset(colonLeft + colonWidth / 2, top + height / 2),
      );
    }
  }

  static const int side = 466;

  /// The watch insists on four time digits, so a hidden time still sends tiny
  /// transparent ones near the centre.
  static const FaceDigitLayout _hidden = FaceDigitLayout._(
    digitWidth: 8,
    digitHeight: 8,
    positions: [
      Point(221, 229),
      Point(229, 229),
      Point(237, 229),
      Point(245, 229),
    ],
    bounds: Rect.zero,
    fontSize: 8,
    colon: null,
  );

  static const double unit = side / 200;

  final int digitWidth;
  final int digitHeight;
  final List<Point<int>> positions;
  final Rect bounds;
  final double fontSize;
  final Offset? colon;

  static TextStyle textStyle({
    required FaceFont font,
    required FaceWeight weight,
    required double size,
    required Color colour,
    double spacing = 0,
  }) => TextStyle(
    fontFamily: switch (font) {
      FaceFont.mono => 'monospace',
      FaceFont.sans => 'Inter',
      FaceFont.display => 'SpaceGrotesk',
    },
    fontSize: size,
    height: 1,
    color: colour,
    letterSpacing: spacing,
    fontWeight: FontWeight.values[weight.value ~/ 100 - 1],
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
  );
}
