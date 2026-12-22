import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';

class RecentEmpty extends StatelessWidget {
  const RecentEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    Localizations.localeOf(context);
    return Semantics(
      container: true,
      label: LocaleKeys.features_phoneEvents_emptyLabel.tr(),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpacing.sm,
          children: [
            Icon(Icons.notifications_off_outlined, size: 22, color: muted),
            Flexible(
              child: Text(
                LocaleKeys.features_phoneEvents_empty.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontSize: 13,
                  color: muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
