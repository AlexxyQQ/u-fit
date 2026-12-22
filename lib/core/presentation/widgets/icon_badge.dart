import 'package:flutter/material.dart';

import 'glyph_icon.dart';

class IconBadge extends StatelessWidget {
  const IconBadge({
    required this.tint,
    this.icon,
    this.glyph,
    this.size = 36,
    this.iconSize = 18,
    super.key,
  }) : assert(icon != null || glyph != null, 'Give an icon or a glyph');

  final IconData? icon;
  final String? glyph;
  final Color tint;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final color = Color.lerp(
      tint,
      Theme.of(context).colorScheme.onSurface,
      0.28,
    )!;
    final glyph = this.glyph;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: size,
        child: glyph == null
            ? Icon(icon, size: iconSize, color: color)
            : Center(
                child: GlyphIcon(glyph: glyph, size: iconSize, color: color),
              ),
      ),
    );
  }
}
