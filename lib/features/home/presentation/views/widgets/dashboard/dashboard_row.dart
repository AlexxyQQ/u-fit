import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

/// `.hw-setting-row` inside a `.list-card`.
class DashboardRow extends StatelessWidget {
  const DashboardRow({
    required this.identifier,
    required this.glyph,
    required this.tint,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.chevron = true,
    this.last = false,
    super.key,
  });

  final String identifier;
  final String glyph;
  final Color tint;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool chevron;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      identifier: identifier,
      button: true,
      enabled: onTap != null,
      child: InkWell(
        key: Key(identifier),
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        child: Opacity(
          opacity: onTap == null ? 0.45 : 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: EdgeInsets.only(top: 10, bottom: last ? 2 : 10),
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 36,
                      child: Center(
                        child: GlyphIcon(
                          glyph: glyph,
                          size: 18,
                          color: Color.lerp(tint, scheme.onSurface, 0.28)!,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          subtitle,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 11.5,
                            height: 1.4,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (chevron)
                    ExcludeSemantics(
                      child: Text(
                        '›',
                        style: TextStyle(
                          fontSize: 20,
                          color: scheme.onSurfaceVariant,
                        ),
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
