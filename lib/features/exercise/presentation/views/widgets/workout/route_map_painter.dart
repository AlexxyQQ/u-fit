import 'dart:math';

import 'package:flutter/rendering.dart';

import '../../../../../../core/presentation/design/map_colors.dart';
import '../../../../domain/entities/route_point.dart';

class RouteMapPainter extends CustomPainter {
  const RouteMapPainter({
    required this.points,
    required this.fit,
    required this.showHead,
    required this.line,
  });

  static const double viewWidth = 300;
  static const double viewHeight = 160;
  static const double padding = 16;
  static const double lineWidth = 4.5;
  static const double streetWidth = 5;
  static const double startRadius = 5;
  static const double headRadius = 6.5;
  static const double headRing = 2;

  final List<RoutePoint> points;
  final BoxFit fit;
  final bool showHead;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final widthScale = size.width / viewWidth;
    final heightScale = size.height / viewHeight;
    final scale = fit == BoxFit.cover
        ? max(widthScale, heightScale)
        : min(widthScale, heightScale);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(
        (size.width - viewWidth * scale) / 2,
        (size.height - viewHeight * scale) / 2,
      )
      ..scale(scale);
    paintGround(canvas);
    canvas.restore();
    if (points.isEmpty) {
      return;
    }
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    paintRoute(canvas, size: size, scale: scale);
    canvas.restore();
  }

  void paintGround(Canvas canvas) {
    canvas
      ..drawRect(
        const Rect.fromLTWH(0, 0, viewWidth, viewHeight),
        Paint()..color = MapColors.ground,
      )
      ..drawRect(
        const Rect.fromLTWH(96, 44, 92, 62),
        Paint()..color = MapColors.park,
      )
      ..drawPath(
        Path()
          ..moveTo(0, 132)
          ..quadraticBezierTo(80, 106, 150, 136)
          ..quadraticBezierTo(220, 166, 300, 118)
          ..lineTo(300, 160)
          ..lineTo(0, 160)
          ..close(),
        Paint()..color = MapColors.water,
      );
    final street = Paint()
      ..color = MapColors.street
      ..style = PaintingStyle.stroke
      ..strokeWidth = streetWidth;
    for (final y in const [30.0, 80.0, 118.0]) {
      canvas.drawLine(Offset(0, y), Offset(viewWidth, y), street);
    }
    for (final x in const [48.0, 92.0, 192.0, 246.0]) {
      canvas.drawLine(Offset(x, 0), Offset(x, viewHeight), street);
    }
  }

  void paintRoute(Canvas canvas, {required Size size, required double scale}) {
    final meanLatitude =
        points.map((point) => point.latitude).reduce((a, b) => a + b) /
        points.length;
    final stretch = cos(meanLatitude * pi / 180);
    final flat = [
      for (final point in points)
        Offset(point.longitude * stretch, -point.latitude),
    ];
    final left = flat.map((point) => point.dx).reduce(min);
    final right = flat.map((point) => point.dx).reduce(max);
    final top = flat.map((point) => point.dy).reduce(min);
    final bottom = flat.map((point) => point.dy).reduce(max);
    final spanX = right - left;
    final spanY = bottom - top;
    final room = Size(
      max(size.width - padding * 2, 1),
      max(size.height - padding * 2, 1),
    );
    final zoom = spanX == 0 && spanY == 0
        ? 0.0
        : min(
            spanX == 0 ? double.infinity : room.width / spanX,
            spanY == 0 ? double.infinity : room.height / spanY,
          );
    final origin = Offset(
      (size.width - spanX * zoom) / 2 - left * zoom,
      (size.height - spanY * zoom) / 2 - top * zoom,
    );
    final placed = [for (final point in flat) point * zoom + origin];
    if (placed.length > 1) {
      final path = Path()..moveTo(placed.first.dx, placed.first.dy);
      for (final point in placed.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = lineWidth * scale
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.drawCircle(
      placed.first,
      startRadius * scale,
      Paint()..color = MapColors.start,
    );
    if (showHead) {
      canvas
        ..drawCircle(placed.last, headRadius * scale, Paint()..color = line)
        ..drawCircle(
          placed.last,
          headRadius * scale,
          Paint()
            ..color = MapColors.markerRing
            ..style = PaintingStyle.stroke
            ..strokeWidth = headRing * scale,
        );
    }
  }

  @override
  bool shouldRepaint(RouteMapPainter oldDelegate) =>
      oldDelegate.points.length != points.length ||
      oldDelegate.points.lastOrNull != points.lastOrNull ||
      oldDelegate.line != line ||
      oldDelegate.fit != fit ||
      oldDelegate.showHead != showHead;
}
