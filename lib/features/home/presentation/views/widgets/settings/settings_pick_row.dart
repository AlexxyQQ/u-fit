import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

/// Mockup `.pick-row`: label left, value capsule with a chevron right.
class SettingsPickRow extends StatelessWidget {
  const SettingsPickRow({
    required this.identifier,
    required this.label,
    required this.value,
    required this.onTap,
    this.valueMinWidth = 0,
    super.key,
  });

  final String identifier;
  final String label;
  final String value;
  final VoidCallback? onTap;

  /// `.photo-controls .pick-value`: a wider capsule that spreads text and chevron.
  final double valueMinWidth;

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
        child: Opacity(
          opacity: onTap == null ? 0.45 : 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(fontSize: 13),
                  ),
                ),
                Flexible(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.onSurface.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: 36,
                        minWidth: valueMinWidth,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          spacing: 9,
                          children: [
                            Flexible(
                              child: Text(
                                value,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.expand_more_rounded,
                              size: 16,
                              color: scheme.primary,
                            ),
                          ],
                        ),
                      ),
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
