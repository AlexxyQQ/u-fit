import 'package:flutter/material.dart';

import '../design/app_spacing.dart';
import 'icon_badge.dart';

class PermissionRow extends StatelessWidget {
  const PermissionRow({
    required this.identifier,
    required this.title,
    required this.message,
    required this.granted,
    required this.allowLabel,
    required this.grantedLabel,
    required this.onAllow,
    this.icon,
    super.key,
  });

  final String identifier;
  final String title;
  final String message;
  final bool granted;
  final String allowLabel;
  final String grantedLabel;
  final VoidCallback onAllow;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final glyph = icon;
    final action = granted ? grantedLabel : allowLabel;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: glyph == null
            ? Border(bottom: BorderSide(color: scheme.outlineVariant))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            if (glyph != null) ...[
              IconBadge(icon: glyph, tint: scheme.secondary),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  if (glyph == null)
                    Text(
                      message,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Semantics(
                identifier: identifier,
                child: OutlinedButton(
                  key: Key(identifier),
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(70, glyph == null ? 36 : 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    disabledForegroundColor: scheme.tertiary,
                    side: granted ? BorderSide(color: scheme.tertiary) : null,
                  ),
                  onPressed: granted ? null : onAllow,
                  child: glyph != null && granted
                      ? Icon(
                          Icons.check_rounded,
                          semanticLabel: '$action $title. $message',
                        )
                      : Text(
                          action,
                          textAlign: TextAlign.center,
                          semanticsLabel: glyph == null
                              ? '$action $title'
                              : '$action $title. $message',
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
