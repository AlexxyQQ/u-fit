import 'package:flutter/rendering.dart';

import '../../../../../../core/presentation/design/svg_path.dart';

class PoolPainter extends CustomPainter {
  const PoolPainter({
    required this.water,
    required this.lane,
    required this.swimmer,
  });

  static const double viewWidth = 300;
  static const double viewHeight = 120;
  static const double laneWidth = 2;
  static const double dash = 3;
  static const double dashStep = 10;
  static const double swimmerWidth = 4;
  static const String snake =
      'M14 12H284a12 12 0 0 1 0 24H16a12 12 0 0 0 0 24H284a12 12 0 0 1 0 24H16a12 12 0 0 0 0 24H284';

  final Color water;
  final Color lane;
  final Color swimmer;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / viewWidth, size.height / viewHeight)
      ..drawRect(
        const Rect.fromLTWH(0, 0, viewWidth, viewHeight),
        Paint()..color = water,
      );
    final lanes = Paint()
      ..color = lane
      ..strokeWidth = laneWidth;
    for (final y in const [24.0, 48.0, 72.0, 96.0]) {
      for (var x = 0.0; x < viewWidth; x += dashStep) {
        canvas.drawLine(Offset(x, y), Offset(x + dash, y), lanes);
      }
    }
    canvas.drawPath(
      SvgPath.parse(data: snake),
      Paint()
        ..color = swimmer
        ..style = PaintingStyle.stroke
        ..strokeWidth = swimmerWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(PoolPainter oldDelegate) =>
      oldDelegate.water != water ||
      oldDelegate.lane != lane ||
      oldDelegate.swimmer != swimmer;
}
