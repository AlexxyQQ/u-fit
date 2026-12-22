import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class TestCallButton extends StatelessWidget {
  const TestCallButton({
    required this.identifier,
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
  });

  final String identifier;
  final IconData icon;
  final String label;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: identifier,
    container: true,
    button: true,
    enabled: onPressed != null,
    label: semanticLabel,
    onTap: onPressed,
    excludeSemantics: true,
    child: OutlinedButton(
      key: Key(identifier),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: 6,
        ),
      ),
      onPressed: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          Icon(icon, size: 20),
          FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
        ],
      ),
    ),
  );
}
