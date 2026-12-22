import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class LapButton extends StatelessWidget {
  const LapButton({
    required this.identifier,
    required this.label,
    required this.icon,
    required this.onPressed,
    super.key,
  });

  static const double diameter = 72;
  static const double iconSize = 28;

  final String identifier;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: identifier,
    child: Tactile(
      child: OutlinedButton(
        key: Key(identifier),
        style: OutlinedButton.styleFrom(
          fixedSize: const Size.square(diameter),
          minimumSize: const Size.square(diameter),
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
        ),
        onPressed: () {
          FeedbackScope.cue(context, cue: FeedbackCue.detent);
          onPressed();
        },
        child: Icon(icon, size: iconSize, semanticLabel: label),
      ),
    ),
  );
}
