import 'package:flutter/material.dart';

/// `.foot-note`: 11.5px muted caption with a 6px top margin.
class FootNote extends StatelessWidget {
  const FootNote({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontSize: 11.5,
        height: 1.45,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
