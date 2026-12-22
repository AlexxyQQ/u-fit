import 'package:flutter/material.dart';

import '../../services/feedback/domain/enums/feedback_cue.dart';
import '../design/app_radius.dart';
import '../feedback/feedback_scope.dart';
import 'icon_badge.dart';

class OptionTile extends StatelessWidget {
  const OptionTile({
    required this.identifier,
    required this.icon,
    required this.tint,
    required this.title,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
    this.hint,
    this.minHeight = 112,
    super.key,
  });

  final String identifier;
  final IconData icon;
  final Color tint;
  final String title;
  final String? hint;
  final bool selected;
  final String semanticLabel;
  final VoidCallback? onTap;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.lg);
    final tap = onTap;
    final note = hint;
    return Opacity(
      opacity: tap == null && !selected ? 0.45 : 1,
      child: MergeSemantics(
        child: Semantics(
          identifier: identifier,
          label: semanticLabel,
          button: true,
          enabled: tap != null,
          selected: selected,
          child: Material(
            color: scheme.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(
                color: selected ? scheme.tertiary : scheme.outlineVariant,
                width: 1.5,
              ),
            ),
            child: InkWell(
              key: Key(identifier),
              borderRadius: radius,
              onTap: tap == null
                  ? null
                  : () {
                      FeedbackScope.cue(context, cue: FeedbackCue.detent);
                      tap();
                    },
              child: ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight),
                  child: Stack(
                    fit: StackFit.passthrough,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 12,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 5,
                          children: [
                            IconBadge(icon: icon, tint: tint),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontSize: 12.5,
                                height: 1.25,
                              ),
                            ),
                            if (note != null)
                              Text(
                                note,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected ? scheme.tertiary : null,
                            border: Border.all(
                              color: selected
                                  ? scheme.tertiary
                                  : scheme.outline,
                              width: 1.5,
                            ),
                          ),
                          child: selected
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 12,
                                  color: scheme.onTertiary,
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
