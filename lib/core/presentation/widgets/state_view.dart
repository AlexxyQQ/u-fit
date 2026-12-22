import 'package:flutter/material.dart';

import '../design/app_spacing.dart';
import '../design/enums/status_tone.dart';
import 'raised_button.dart';
import 'status_mark.dart';

class StateView extends StatelessWidget {
  const StateView({
    required this.identifier,
    required this.tone,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String identifier;
  final StatusTone tone;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = actionLabel;
    return Semantics(
      key: Key(identifier),
      identifier: identifier,
      container: true,
      liveRegion: tone == StatusTone.error,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            StatusMark(tone: tone, size: 54),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (label != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: RaisedButton(
                  identifier: '${identifier}_action',
                  label: label,
                  onPressed: onAction,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
