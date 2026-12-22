import 'package:flutter/widgets.dart';

class StatItem {
  const StatItem({
    required this.value,
    required this.label,
    required this.tint,
    this.icon,
    this.glyph,
  }) : assert(icon != null || glyph != null, 'Give an icon or a glyph');

  final IconData? icon;
  final String? glyph;
  final String value;
  final String label;
  final Color tint;
}
