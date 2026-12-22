import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class ReportGoalChip extends StatelessWidget {
  const ReportGoalChip({required this.label, required this.met, super.key});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      fontSize: 11.5,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );
    return Container(
      constraints: const BoxConstraints(minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: (met ? scheme.tertiary : scheme.error).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          if (met)
            Icon(Icons.check_rounded, size: 14, color: scheme.tertiary)
          else
            ExcludeSemantics(
              child: Text(
                '!',
                style: style?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          Flexible(child: Text(label, style: style)),
        ],
      ),
    );
  }
}
