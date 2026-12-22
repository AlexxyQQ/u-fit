import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    required this.identifier,
    required this.label,
    required this.value,
    required this.art,
    required this.onTap,
    this.direction = Axis.vertical,
    super.key,
  });

  final String identifier;
  final String label;
  final String value;
  final Widget art;
  final VoidCallback onTap;
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final radius = BorderRadius.circular(AppRadius.md);
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: muted)),
        Text(value, style: theme.textTheme.titleSmall),
      ],
    );
    final picture = ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        child: Align(widthFactor: 1, heightFactor: 1, child: art),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        identifier: identifier,
        button: true,
        child: Material(
          color: theme.colorScheme.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: InkWell(
            key: Key(identifier),
            borderRadius: radius,
            onTap: onTap,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: direction == Axis.horizontal
                      ? Row(
                          spacing: AppSpacing.md,
                          children: [
                            picture,
                            Expanded(child: text),
                            const SizedBox(width: AppSpacing.md),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 6,
                          children: [picture, text],
                        ),
                ),
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: ExcludeSemantics(
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: muted,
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
