import 'package:flutter/material.dart';

/// Mockup `.foot-note`.
class SettingsFootNote extends StatelessWidget {
  const SettingsFootNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 11.5,
          height: 1.45,
          color: theme.colorScheme.outline,
        ),
      ),
    );
  }
}
