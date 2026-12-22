import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

/// Mockup `.dash-card.list-card`: rows divided by hairlines. With
/// [divided] false it is a plain `.dash-card` that stacks [children] by [gap].
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    required this.children,
    this.divided = true,
    this.gap = 0,
    this.padding,
    super.key,
  });

  final List<Widget> children;
  final bool divided;
  final double gap;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding:
            padding ??
            (divided
                ? const EdgeInsets.symmetric(horizontal: 16, vertical: 6)
                : const EdgeInsets.all(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            for (final (index, child) in children.indexed) ...[
              if (divided && index > 0)
                Divider(height: 1, color: scheme.outlineVariant),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
