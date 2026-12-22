import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class NotifyLane extends StatelessWidget {
  const NotifyLane({
    required this.on,
    required this.icon,
    required this.tint,
    super.key,
  });

  final bool on;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      spacing: 10,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconBadge(icon: icon, tint: on ? tint : scheme.onSurfaceVariant),
            Positioned(right: -4, bottom: -3, child: ToggleMark(on: on)),
          ],
        ),
        Expanded(
          child: DashedLine(
            color: (on ? scheme.onSurface : scheme.onSurfaceVariant).withValues(
              alpha: 0.7,
            ),
            arrow: on,
          ),
        ),
      ],
    );
  }
}
