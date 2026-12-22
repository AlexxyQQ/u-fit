import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../enums/permission_checklist_item.dart';

class AllAllowedRow extends StatelessWidget {
  const AllAllowedRow({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Localizations.localeOf(context);
    final names = PermissionChecklistItem.available.map((item) => item.title);
    return Semantics(
      identifier: 'phone_events_all_allowed',
      container: true,
      image: true,
      label: LocaleKeys.features_phoneEvents_allAllowedLabel.tr(
        namedArgs: {'names': names.join(', ')},
      ),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            IconBadge(
              icon: Icons.check_rounded,
              tint: theme.colorScheme.tertiary,
            ),
            Expanded(
              child: Text(
                LocaleKeys.features_phoneEvents_allAllowed.tr(),
                style: theme.textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
