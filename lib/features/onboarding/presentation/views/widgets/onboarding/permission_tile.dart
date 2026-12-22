import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../phone_events/presentation/enums/permission_checklist_item.dart';

class PermissionTile extends StatelessWidget {
  const PermissionTile({
    required this.item,
    required this.granted,
    required this.onAllow,
    super.key,
  });

  final PermissionChecklistItem item;
  final bool granted;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) => OptionTile(
    identifier: 'onboarding_permission_${item.name}',
    icon: item.icon,
    tint: Theme.of(context).colorScheme.secondary,
    title: item.title,
    hint: item.hint,
    selected: granted,
    semanticLabel: granted
        ? LocaleKeys.features_onboarding_permissions_allowedLabel.tr(
            namedArgs: {'title': item.title},
          )
        : LocaleKeys.features_onboarding_permissions_allowLabel.tr(
            namedArgs: {'title': item.title, 'message': item.message},
          ),
    onTap: granted ? null : onAllow,
  );
}
