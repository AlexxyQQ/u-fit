import 'dart:math';

import 'package:flutter/widgets.dart';

class SectorClipper extends CustomClipper<Path> {
  const SectorClipper({required this.fraction});

  final double fraction;

  @override
  Path getClip(Size size) {
    final bounds = Offset.zero & size;
    if (fraction >= 1) {
      return Path()..addRect(bounds);
    }
    final center = bounds.center;
    return Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: size.longestSide),
        -pi / 2,
        2 * pi * fraction,
        false,
      )
      ..close();
  }

  @override
  bool shouldReclip(SectorClipper oldClipper) =>
      oldClipper.fraction != fraction;
}
