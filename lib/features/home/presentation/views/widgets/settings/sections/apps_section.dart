import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../widgets_exports.dart';

/// No third-party health link exists in the app yet, so every action is
/// disabled rather than pretending to connect.
class AppsSettingsSection extends StatelessWidget {
  const AppsSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final apps = [
      (
        key: 'strava',
        name: LocaleKeys.features_home_settings_appsSection_strava.tr(),
        note: LocaleKeys.features_home_settings_appsSection_stravaNote.tr(),
      ),
      (
        key: 'apple',
        name: LocaleKeys.features_home_settings_appsSection_apple.tr(),
        note: LocaleKeys.features_home_settings_appsSection_appleNote.tr(),
      ),
      (
        key: 'google',
        name: LocaleKeys.features_home_settings_appsSection_google.tr(),
        note: LocaleKeys.features_home_settings_appsSection_googleNote.tr(),
      ),
    ];
    return SettingsGroup(
      identifier: 'settings_group_apps',
      title: LocaleKeys.features_home_settings_apps_title.tr(),
      summary: LocaleKeys.features_home_settings_appsSection_none.tr(),
      children: [
        SettingsCard(
          children: [
            for (final app in apps)
              _AppsRow(
                title: app.name,
                detail: app.note,
                identifier: 'settings_apps_${app.key}',
                label: LocaleKeys.features_home_settings_appsSection_connect
                    .tr(),
              ),
            _AppsRow(
              title: LocaleKeys.features_home_settings_apps_export.tr(),
              detail: LocaleKeys.features_home_settings_apps_exportDetail.tr(),
              identifier: 'settings_apps_export',
              label: LocaleKeys.features_home_settings_appsSection_exportButton
                  .tr(),
            ),
          ],
        ),
        SettingsFootNote(
          LocaleKeys.features_home_settings_apps_linkDetail.tr(),
        ),
      ],
    );
  }
}

class _AppsRow extends StatelessWidget {
  const _AppsRow({
    required this.title,
    required this.detail,
    required this.identifier,
    required this.label,
  });

  final String title;
  final String detail;
  final String identifier;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: SettingsRowText(title: title, detail: detail),
        ),
        SettingsPillButton(
          identifier: identifier,
          label: label,
          onPressed: null,
        ),
      ],
    ),
  );
}
