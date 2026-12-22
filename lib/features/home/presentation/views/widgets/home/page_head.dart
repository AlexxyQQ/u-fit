import 'package:flutter/material.dart';

class PageHead extends StatelessWidget {
  const PageHead({
    required this.identifier,
    required this.title,
    this.kicker,
    super.key,
  });

  final String identifier;
  final String? kicker;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (kicker != null)
          Text(
            kicker!,
            style: theme.textTheme.labelMedium?.copyWith(
              fontSize: 11.5,
              height: 1.4,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        Semantics(
          identifier: identifier,
          header: true,
          child: Text(
            title,
            key: Key(identifier),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 24,
              letterSpacing: -0.72,
              height: 1.15,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
