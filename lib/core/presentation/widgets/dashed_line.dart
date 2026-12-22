import 'package:flutter/material.dart';

import 'dashed_line_painter.dart';

class DashedLine extends StatelessWidget {
  const DashedLine({required this.color, this.arrow = false, super.key});

  final Color color;
  final bool arrow;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 10,
    child: CustomPaint(
      painter: DashedLinePainter(color: color, arrow: arrow),
    ),
  );
}
