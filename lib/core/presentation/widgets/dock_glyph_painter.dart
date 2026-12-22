import 'package:flutter/material.dart';

import 'dock_glyph.dart';

/// The 24x24 stroked glyphs from the prototype's dock markup.
class DockGlyphPainter extends CustomPainter {
  const DockGlyphPainter({required this.glyph, required this.color});

  final DockGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 24;
    canvas.scale(unit);
    final round = glyph == DockGlyph.exercise || glyph == DockGlyph.settings;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = round ? StrokeCap.round : StrokeCap.butt
      ..strokeJoin = glyph == DockGlyph.exercise
          ? StrokeJoin.round
          : StrokeJoin.miter;
    const arc = Radius.circular(2);
    switch (glyph) {
      case DockGlyph.watch:
        canvas
          ..drawCircle(const Offset(12, 12), 7, paint)
          ..drawPath(
            Path()
              ..moveTo(12, 9)
              ..lineTo(12, 12)
              ..lineTo(14, 14),
            paint,
          )
          ..drawPath(
            Path()
              ..moveTo(16.51, 17.35)
              ..lineTo(16.16, 21.18)
              ..arcToPoint(const Offset(14.16, 23), radius: arc)
              ..lineTo(9.83, 23)
              ..arcToPoint(const Offset(7.83, 21.18), radius: arc)
              ..lineTo(7.48, 17.35)
              ..moveTo(7.49, 6.65)
              ..lineTo(7.84, 2.82)
              ..arcToPoint(const Offset(9.83, 1), radius: arc)
              ..lineTo(14.18, 1)
              ..arcToPoint(const Offset(16.18, 2.82), radius: arc)
              ..lineTo(16.53, 6.65),
            paint,
          );
      case DockGlyph.faces:
        for (final origin in const [
          Offset(3, 3),
          Offset(14, 3),
          Offset(14, 14),
          Offset(3, 14),
        ]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              origin & const Size(7, 7),
              const Radius.circular(1.5),
            ),
            paint,
          );
        }
      case DockGlyph.exercise:
        canvas
          ..drawCircle(const Offset(14, 4), 2, paint)
          ..drawPath(
            Path()
              ..moveTo(8, 20)
              ..relativeLineTo(3, -5)
              ..relativeLineTo(-3, -3)
              ..relativeLineTo(4, -5)
              ..relativeLineTo(3, 3)
              ..relativeLineTo(3, 1)
              ..moveTo(13, 14)
              ..relativeLineTo(3, 2)
              ..relativeLineTo(0, 5)
              ..moveTo(5, 12)
              ..relativeLineTo(3, -4)
              ..relativeLineTo(4, 0),
            paint,
          );
      case DockGlyph.settings:
        final path = Path();
        for (final line in const [
          [4.0, 6.0, 13.0],
          [17.0, 6.0, 20.0],
          [4.0, 12.0, 7.0],
          [11.0, 12.0, 20.0],
          [4.0, 18.0, 15.0],
          [19.0, 18.0, 20.0],
        ]) {
          path
            ..moveTo(line[0], line[1])
            ..lineTo(line[2], line[1]);
        }
        canvas
          ..drawPath(path, paint)
          ..drawCircle(const Offset(15, 6), 2, paint)
          ..drawCircle(const Offset(9, 12), 2, paint)
          ..drawCircle(const Offset(17, 18), 2, paint);
    }
  }

  @override
  bool shouldRepaint(DockGlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
