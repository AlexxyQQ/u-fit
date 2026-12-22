import 'package:flutter/rendering.dart';

class FilledGlyphPainter extends CustomPainter {
  const FilledGlyphPainter({required this.path, required this.color});

  final Path path;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 24, size.height / 24)
      ..drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(FilledGlyphPainter oldDelegate) =>
      oldDelegate.path != path || oldDelegate.color != color;
}
