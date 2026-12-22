import 'dart:math';

import 'package:flutter/material.dart';

import '../design/enums/watch_face_style.dart';
import '../design/watch_colors.dart';

class WatchDialPainter extends CustomPainter {
  const WatchDialPainter({
    required this.face,
    required this.time,
    required this.accent,
    required this.style,
    this.still = false,
  });

  static const Offset _center = Offset(100, 100);

  final WatchFaceStyle face;
  final DateTime time;
  final Color accent;
  final TextStyle style;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.shortestSide / 200);
    switch (face) {
      case WatchFaceStyle.rotary:
        _rotary(canvas);
      case WatchFaceStyle.braun:
        _braun(canvas);
      case WatchFaceStyle.orbit:
        _orbit(canvas);
      case WatchFaceStyle.pill:
        _pill(canvas);
      case WatchFaceStyle.radar:
        _radar(canvas);
      case WatchFaceStyle.pebble:
        _pebble(canvas);
    }
    if (still) {
      for (final side in const [-1, 1]) {
        canvas.drawCircle(
          face.clock + Offset(0, side * face.digitHeight * 0.18),
          face.digitHeight * 0.07,
          Paint()..color = accent,
        );
      }
    }
    canvas.restore();
  }

  double get _hourTurn => (time.hour % 12 + time.minute / 60) / 12;

  double get _minuteTurn => (time.minute + time.second / 60) / 60;

  double get _secondTurn => time.second / 60;

  String get _hours => '${time.hour}'.padLeft(2, '0');

  String get _minutes => '${time.minute}'.padLeft(2, '0');

  Offset _at(double turn, double radius) {
    final angle = 2 * pi * turn - pi / 2;
    return _center + Offset(cos(angle), sin(angle)) * radius;
  }

  void _disc(Canvas canvas, double radius, Color color, [Offset? at]) =>
      canvas.drawCircle(at ?? _center, radius, Paint()..color = color);

  void _ring(Canvas canvas, double radius, Color color, double width) =>
      canvas.drawCircle(
        _center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = color,
      );

  void _line(
    Canvas canvas,
    Offset from,
    Offset to,
    Color color,
    double width,
  ) => canvas.drawLine(
    from,
    to,
    Paint()
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..color = color,
  );

  void _hand(
    Canvas canvas,
    double turn,
    double length,
    Color color,
    double width, {
    double tail = 0,
  }) => _line(canvas, _at(turn, -tail), _at(turn, length), color, width);

  void _text(
    Canvas canvas,
    String text,
    Offset at,
    double fontSize,
    Color color, {
    String? family,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(
          fontFamily: family,
          fontSize: fontSize,
          height: 1,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, at - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }

  void _icon(Canvas canvas, IconData icon, Offset at) => _text(
    canvas,
    String.fromCharCode(icon.codePoint),
    at,
    22,
    WatchColors.ink,
    family: icon.fontFamily,
  );

  void _rotary(Canvas canvas) {
    _disc(canvas, 100, WatchColors.face);
    _ring(canvas, 62, WatchColors.track, 3);
    _disc(canvas, 34, WatchColors.hub);
    _ring(canvas, 34, WatchColors.hubRim, 1.5);
    if (still) {
      return;
    }
    final minute = _at(time.minute / 60, 62);
    _text(canvas, _hours, face.clock, 23, WatchColors.ink);
    _disc(canvas, 13, accent, minute);
    _text(
      canvas,
      _minutes,
      minute,
      9.5,
      accent.computeLuminance() < 0.18 ? Colors.white : Colors.black,
    );
  }

  void _braun(Canvas canvas) {
    _disc(canvas, 100, WatchColors.dialBraun);
    for (var i = 0; i < 12; i++) {
      _line(
        canvas,
        _at(i / 12, 82),
        _at(i / 12, 91),
        WatchColors.tick,
        i % 3 == 0 ? 3 : 1.4,
      );
    }
    if (still) {
      return;
    }
    _hand(canvas, _hourTurn, 46, WatchColors.ink, 5.5, tail: 6);
    _hand(canvas, _minuteTurn, 68, WatchColors.ink, 3.5, tail: 10);
    _hand(canvas, _secondTurn, 76, accent, 2, tail: 16);
    _disc(canvas, 5, accent);
  }

  void _orbit(Canvas canvas) {
    _disc(canvas, 100, WatchColors.dialOrbit);
    for (final radius in const [38.0, 62.0, 84.0]) {
      _ring(canvas, radius, WatchColors.orbitRing, 1.5);
    }
    if (still) {
      return;
    }
    _disc(canvas, 7, WatchColors.ink, _at(_hourTurn, 38));
    _disc(canvas, 6, accent, _at(_minuteTurn, 62));
    _disc(canvas, 4, WatchColors.second, _at(_secondTurn, 84));
  }

  void _pill(Canvas canvas) {
    _disc(canvas, 100, WatchColors.dialPill);
    for (final (rect, rim, width) in [
      (const Rect.fromLTWH(42, 42, 116, 44), WatchColors.pillRim, 1.0),
      (const Rect.fromLTWH(42, 96, 54, 54), accent, 2.0),
      (const Rect.fromLTWH(104, 96, 54, 54), WatchColors.second, 2.0),
    ]) {
      final shape = RRect.fromRectAndRadius(
        rect,
        Radius.circular(rect.height / 2),
      );
      canvas
        ..drawRRect(shape, Paint()..color = WatchColors.pillFill)
        ..drawRRect(
          shape,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..color = rim,
        );
    }
    _icon(canvas, Icons.favorite, const Offset(69, 123));
    _icon(canvas, Icons.bolt, const Offset(131, 123));
    if (!still) {
      _text(canvas, '$_hours:$_minutes', face.clock, 22, WatchColors.ink);
    }
  }

  void _radar(Canvas canvas) {
    _disc(canvas, 100, WatchColors.dialRadar);
    _ring(canvas, 82, WatchColors.radarRing, 1.5);
    _ring(canvas, 54, WatchColors.radarRing, 1.5);
    if (still) {
      return;
    }
    _hand(canvas, _secondTurn, 84, accent, 2.5);
    _disc(canvas, 4.5, accent, _at(_secondTurn, 84));
    _text(canvas, '$_hours:$_minutes', face.clock, 20, WatchColors.ink);
  }

  void _pebble(Canvas canvas) {
    _disc(canvas, 100, WatchColors.dialPebble);
    _disc(canvas, 68, WatchColors.pebble);
    _ring(canvas, 68, WatchColors.pebbleRim, 2);
    if (still) {
      return;
    }
    _hand(canvas, _hourTurn, 44, WatchColors.ink, 6);
    _hand(canvas, _minuteTurn, 60, accent, 4);
    _disc(canvas, 6, WatchColors.ink);
  }

  @override
  bool shouldRepaint(WatchDialPainter oldDelegate) =>
      oldDelegate.face != face ||
      oldDelegate.time != time ||
      oldDelegate.accent != accent;
}
