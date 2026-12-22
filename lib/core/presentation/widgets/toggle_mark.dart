import 'package:flutter/material.dart';

class ToggleMark extends StatelessWidget {
  const ToggleMark({required this.on, this.icon, this.size = 18, super.key});

  final bool on;
  final IconData? icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? scheme.tertiary : scheme.onSurfaceVariant,
        border: Border.all(color: scheme.surface, width: 1.5),
      ),
      child: Icon(
        icon ?? (on ? Icons.check_rounded : Icons.close_rounded),
        size: size * 0.6,
        color: on ? scheme.onTertiary : scheme.surface,
      ),
    );
  }
}
