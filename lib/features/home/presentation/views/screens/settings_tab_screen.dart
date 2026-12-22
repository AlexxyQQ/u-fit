import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../enums/dashboard_tab.dart';
import '../widgets/home/widgets_exports.dart';
import '../widgets/settings/sections/alarms_section.dart';
import '../widgets/settings/sections/apps_section.dart';
import '../widgets/settings/sections/connection_section.dart';
import '../widgets/settings/sections/contacts_section.dart';
import '../widgets/settings/sections/developer_section.dart';
import '../widgets/settings/sections/goals_section.dart';
import '../widgets/settings/sections/health_section.dart';
import '../widgets/settings/sections/screen_section.dart';
import '../widgets/settings/sections/you_section.dart';
import '../widgets/settings/widgets_exports.dart';

@RoutePage()
class SettingsTabScreen extends StatelessWidget {
  const SettingsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    const tab = DashboardTab.settings;
    final ready = context.watch<WatchConnectionBloc>().state.isReady;
    return AppContent(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          // #dash-scroll-body 108 + .dash-subview 20.
          TabDock.clearance + AppSpacing.xl,
        ),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              PageHead(
                identifier: tab.titleIdentifier,
                kicker: tab.kicker,
                title: tab.title,
              ),
              if (!ready)
                SettingsBanner(
                  LocaleKeys.features_home_settings_offlineBanner.tr(),
                ),
              const ScreenSettingsSection(),
              const AlarmsSettingsSection(),
              const HealthSettingsSection(),
              const GoalsSettingsSection(),
              const ContactsSettingsSection(),
              const AppsSettingsSection(),
              const BackupSettingsSection(),
              const YouSettingsSection(),
              const DeveloperSettingsSection(),
              const ConnectionSettingsSection(),
            ],
          ),
        ],
      ),
    );
  }
}
