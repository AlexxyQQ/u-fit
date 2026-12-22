import 'dart:async';

import 'package:flutter/material.dart';

import '../motion/tactile.dart';

class BackLink extends StatelessWidget {
  const BackLink({required this.identifier, required this.label, super.key});

  final String identifier;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        identifier: identifier,
        button: true,
        child: Tactile(
          child: TextButton(
            key: Key(identifier),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 44),
              tapTargetSize: MaterialTapTargetSize.padded,
              foregroundColor: theme.colorScheme.primary,
              textStyle: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: () => unawaited(Navigator.of(context).maybePop()),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
