import 'dart:math';

import 'package:flutter/material.dart';

import '../design/app_motion.dart';

class SparkSplash extends InteractiveInkFeature {
  SparkSplash({
    required MaterialInkController controller,
    required super.referenceBox,
    required super.color,
    required bool reduced,
    Offset? position,
    super.onRemoved,
  }) : _position = position ?? referenceBox.size.center(Offset.zero),
       _visible = !reduced,
       super(controller: controller) {
    _progress =
        AnimationController(duration: AppMotion.spark, vsync: controller.vsync)
          ..addListener(controller.markNeedsPaint)
          ..addStatusListener((status) {
            if (status.isCompleted) {
              dispose();
            }
          });
    controller.addInkFeature(this);
    _progress.forward().ignore();
  }

  static const Curve _ease = Cubic(0.16, 1, 0.3, 1);

  final Offset _position;
  final bool _visible;
  late final AnimationController _progress;

  @override
  void paintFeature(Canvas canvas, Matrix4 transform) {
    if (!_visible) {
      return;
    }
    final t = _ease.transform(_progress.value);
    final scale = 1 + 1.4 * t;
    final paint = Paint()
      ..color = color.withValues(alpha: color.a * (1 - t))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6 * scale
      ..strokeCap = StrokeCap.round;
    final bounds = Rect.fromCircle(center: _position, radius: 14 * scale);
    canvas
      ..save()
      ..transform(transform.storage);
    for (var mark = 0; mark < 8; mark++) {
      canvas.drawArc(
        bounds,
        (mark * 45 - 96 + 45 * t) * pi / 180,
        12 * pi / 180,
        false,
        paint,
      );
    }
    canvas.restore();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }
}
