import 'package:flutter/widgets.dart';

import '../design/svg_path.dart';
import 'glyph_painter.dart';

class GlyphIcon extends StatelessWidget {
  const GlyphIcon({
    required this.glyph,
    required this.color,
    required this.size,
    this.stroke = 2,
    super.key,
  });

  final String glyph;
  final Color color;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: GlyphPainter(
        path: SvgPath.parse(data: glyph),
        color: color,
        stroke: stroke,
      ),
    ),
  );
}
