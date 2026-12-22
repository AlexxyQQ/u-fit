import 'package:flutter/material.dart';

import '../../services/feedback/domain/enums/feedback_cue.dart';
import '../design/app_radius.dart';
import '../design/app_spacing.dart';
import '../feedback/feedback_scope.dart';
import '../motion/notch.dart';

class SelectionTile extends StatelessWidget {
  const SelectionTile({
    required this.identifier,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
    super.key,
  });

  final String identifier;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.md);
    return MergeSemantics(
      child: Semantics(
        identifier: identifier,
        button: true,
        selected: selected,
        child: Material(
          color: selected
              ? Color.alphaBlend(
                  scheme.primary.withValues(alpha: 0.14),
                  scheme.surfaceContainer,
                )
              : scheme.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: 1.5,
            ),
          ),
          child: InkWell(
            key: Key(identifier),
            borderRadius: radius,
            onTap: () {
              FeedbackScope.cue(context, cue: FeedbackCue.detent);
              onTap();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Notch(
                    active: selected,
                    child: ExcludeSemantics(child: child),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontVariations: const [FontVariation('wght', 600)],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
