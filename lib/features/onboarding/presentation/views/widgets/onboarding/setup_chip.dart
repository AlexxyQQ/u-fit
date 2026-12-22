import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class SetupChip extends StatelessWidget {
  const SetupChip({
    required this.icon,
    required this.tint,
    required this.label,
    this.direction = Axis.vertical,
    super.key,
  });

  final IconData icon;
  final Color tint;
  final String label;
  final Axis direction;

  @override
  Widget build(BuildContext context) => Flex(
    direction: direction,
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      IconBadge(
        icon: icon,
        tint: tint,
        size: direction == Axis.vertical ? 36 : 28,
        iconSize: direction == Axis.vertical ? 18 : 15,
      ),
      Flexible(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ),
    ],
  );
}
