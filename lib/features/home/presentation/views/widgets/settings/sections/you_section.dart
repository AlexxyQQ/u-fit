import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../../../app/router/app_router.gr.dart';
import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../about_you/presentation/bloc/about_you_cubit.dart';
import '../../../../../../onboarding/presentation/models/bmi_reading.dart';
import '../../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../widgets_exports.dart';

class YouSettingsSection extends StatelessWidget {
  const YouSettingsSection({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<AboutYouCubit>(
    create: (_) {
      final cubit = context.read<GetIt>()<AboutYouCubit>();
      // Only a ready watch can answer; otherwise the static detail shows.
      if (context.read<WatchConnectionBloc>().state.isReady) {
        unawaited(cubit.load(sync: false));
      }
      return cubit;
    },
    child: SettingsGroup(
      identifier: 'settings_group_you',
      title: LocaleKeys.features_home_settings_you_title.tr(),
      summary: LocaleKeys.features_home_settings_you_summary.tr(),
      children: [
        SettingsCard(
          children: [
            BlocSelector<AboutYouCubit, AboutYouState, List<int>?>(
              selector: (state) => state.profile,
              builder: (context, profile) => SettingsActionRow(
                identifier: 'settings_open_about',
                title: LocaleKeys.features_home_settings_you_about.tr(),
                detail:
                    _profileLine(profile) ??
                    LocaleKeys.features_home_settings_you_aboutDetail.tr(),
                onTap: () =>
                    unawaited(context.router.push(const AboutYouRoute())),
              ),
            ),
            // Nothing stores this preference yet; health_today always shows them.
            SettingsSwitchRow(
              identifier: 'settings_estimates_switch',
              title: LocaleKeys.features_home_settings_youSection_estimates
                  .tr(),
              detail: LocaleKeys
                  .features_home_settings_youSection_estimatesDetail
                  .tr(),
              value: true,
              onChanged: null,
            ),
            SettingsActionRow(
              identifier: 'settings_music_row',
              title: LocaleKeys.features_home_settings_you_music.tr(),
              detail: LocaleKeys.features_home_settings_you_musicDetail.tr(),
            ),
          ],
        ),
        const SeedColourCard(),
      ],
    ),
  );

  static String? _profileLine(List<int>? profile) {
    if (profile == null) {
      return null;
    }
    final reading = BmiReading(heightCm: profile[0], weightKg: profile[1]);
    final args = {
      'bmi': reading.value.toStringAsFixed(1),
      'height': '${profile[0]}',
      'weight': '${profile[1]}',
    };
    // BMI bands do not apply under 18.
    return profile[2] >= 18
        ? LocaleKeys.features_home_settings_youSection_profileBand.tr(
            namedArgs: {...args, 'band': reading.band.title},
          )
        : LocaleKeys.features_home_settings_youSection_profile.tr(
            namedArgs: args,
          );
  }
}
