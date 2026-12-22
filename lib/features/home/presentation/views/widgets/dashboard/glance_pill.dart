import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class GlancePill extends StatelessWidget {
  const GlancePill({
    required this.identifier,
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
    this.live = false,
    this.enabled = true,
    super.key,
  });

  final String identifier;
  final Widget icon;
  final String value;
  final String label;
  final VoidCallback? onTap;
  final bool live;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      identifier: identifier,
      button: onTap != null,
      liveRegion: live,
      child: Tactile(
        enabled: onTap != null,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: Material(
            key: Key(identifier),
            color: scheme.surfaceContainer.withValues(alpha: 0.62),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  child: Row(
                    spacing: 6,
                    children: [
                      icon,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                value,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 11,
                                  height: 1.15,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              label,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.fade,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                                height: 1.1,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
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
