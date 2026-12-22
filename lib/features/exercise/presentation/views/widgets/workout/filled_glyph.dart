import 'package:flutter/widgets.dart';

import '../../../../../../core/presentation/design/svg_path.dart';
import 'filled_glyph_painter.dart';

class FilledGlyph extends StatelessWidget {
  const FilledGlyph({
    required this.glyph,
    required this.color,
    required this.size,
    super.key,
  });

  final String glyph;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: FilledGlyphPainter(
        path: SvgPath.parse(data: glyph),
        color: color,
      ),
    ),
  );
}
