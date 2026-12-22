import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../app_settings/presentation/bloc/theme_cubit.dart';

class SoundSwitch extends StatelessWidget {
  const SoundSwitch({super.key});

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: Semantics(
      identifier: 'settings_sound_switch',
      child: SwitchListTile(
        key: const Key('settings_sound_switch'),
        secondary: const Icon(Icons.volume_up_outlined),
        title: Text(LocaleKeys.features_home_sounds.tr()),
        subtitle: Text(LocaleKeys.features_home_soundsDetail.tr()),
        value: context.select<ThemeCubit, bool>((cubit) => cubit.state.soundOn),
        onChanged: (on) {
          unawaited(context.read<ThemeCubit>().setSoundOn(value: on));
          FeedbackScope.cue(
            context,
            cue: on ? FeedbackCue.chime : FeedbackCue.detent,
            sound: on,
          );
        },
      ),
    ),
  );
}
