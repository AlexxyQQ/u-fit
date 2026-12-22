import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/design/app_spacing.dart';
import '../../../../../home/presentation/enums/dashboard_tab.dart';
import '../../../../../home/presentation/views/widgets/home/page_head.dart';
import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';

/// Mockup `.page-head`: title left, pill right, bottoms aligned, gap 10.
class FacesHead extends StatelessWidget {
  const FacesHead({required this.onDesign, super.key});

  final VoidCallback onDesign;

  @override
  Widget build(BuildContext context) {
    const tab = DashboardTab.faces;
    // A Wrap, not a Row, so the pill drops under the title at large text sizes.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 10,
      runSpacing: AppSpacing.sm,
      children: [
        PageHead(
          identifier: tab.titleIdentifier,
          kicker: tab.kicker,
          title: tab.title,
        ),
        SettingsPillButton(
          identifier: 'watch_faces_editor_button',
          label: LocaleKeys.features_watchFaces_faces_design.tr(),
          onPressed: onDesign,
        ),
      ],
    );
  }
}
