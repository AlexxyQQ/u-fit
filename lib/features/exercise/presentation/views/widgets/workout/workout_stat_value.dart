import 'package:flutter/material.dart';

class WorkoutStatValue extends StatelessWidget {
  const WorkoutStatValue({
    required this.value,
    required this.size,
    this.splitUnit = false,
    super.key,
  });

  static const double unitSize = 11;

  final String value;
  final double size;
  final bool splitUnit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.titleSmall?.copyWith(
      fontSize: size,
      height: 1.1,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final space = value.indexOf(' ');
    if (!splitUnit || space < 0) {
      return Text(value, style: style);
    }
    return Text.rich(
      TextSpan(
        text: value.substring(0, space),
        children: [
          TextSpan(
            text: value.substring(space),
            style: const TextStyle(
              fontSize: unitSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      style: style,
    );
  }
}
