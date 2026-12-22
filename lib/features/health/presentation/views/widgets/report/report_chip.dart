import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class ReportChip extends StatelessWidget {
  const ReportChip({required this.label, required this.good, super.key});

  final String label;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = good ? scheme.tertiary : scheme.error;
    return Align(
      alignment: Alignment.centerLeft,
      child: DecoratedBox(
        key: const Key('health_chip'),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                if (good)
                  Icon(Icons.check_rounded, size: 14, color: accent)
                else
                  Text(
                    '!',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
