import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../enums/dashboard_link.dart';
import '../widgets_exports.dart';

class DeveloperSettingsSection extends StatelessWidget {
  const DeveloperSettingsSection({super.key});

  @override
  Widget build(BuildContext context) => SettingsGroup(
    identifier: 'settings_group_developer',
    title: LocaleKeys.features_home_settings_developer_title.tr(),
    summary: LocaleKeys.features_home_settings_developer_summary.tr(),
    children: [
      SettingsCard(
        children: [
          SettingsFootNote(
            LocaleKeys.features_home_settings_developer_note.tr(),
          ),
          SettingsActionRow(
            identifier: DashboardLink.watchTest.identifier,
            title: LocaleKeys.features_home_settings_developer_test.tr(),
            detail: LocaleKeys.features_home_settings_developer_testDetail.tr(),
            onTap: () =>
                unawaited(context.router.push(DashboardLink.watchTest.route)),
          ),
        ],
      ),
    ],
  );
}
