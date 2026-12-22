import 'package:flutter/material.dart';

class RingedThumbShape extends SliderComponentShape {
  const RingedThumbShape();

  static const double radius = 11;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final grown = radius * (1 + 0.3 * activationAnimation.value);
    context.canvas
      ..drawCircle(center, grown, Paint()..color = Colors.white)
      ..drawCircle(
        center,
        grown - 1.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = sliderTheme.activeTrackColor!,
      );
  }
}
