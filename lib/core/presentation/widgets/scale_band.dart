import 'package:flutter/widgets.dart';

class ScaleBand {
  const ScaleBand({
    required this.upTo,
    required this.color,
    required this.label,
  });

  final double upTo;
  final Color color;
  final String label;
}
