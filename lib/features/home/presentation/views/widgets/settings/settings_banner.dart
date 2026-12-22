import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../dashboard/dashed_outline_painter.dart';

/// Mockup `.watch-banner`: dashed status strip.
class SettingsBanner extends StatelessWidget {
  const SettingsBanner(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: CustomPaint(
        foregroundPainter: DashedOutlinePainter(
          color: theme.colorScheme.outline,
          radius: AppRadius.md,
        ),
        child: Material(
          color: theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
