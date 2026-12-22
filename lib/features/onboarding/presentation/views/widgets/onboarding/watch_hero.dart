import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../app_settings/presentation/bloc/theme_cubit.dart';
import '../../../bloc/onboarding_cubit.dart';

class WatchHero extends StatelessWidget {
  const WatchHero({required this.size, this.dimmed = false, super.key});

  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final face = context.select<OnboardingCubit, WatchFaceStyle>(
      (cubit) => cubit.state.face,
    );
    return WindTurn(
      trigger: face,
      child: WatchPreview(
        size: size,
        semanticLabel: LocaleKeys.features_onboarding_watch_preview.tr(),
        child: SweepReveal(
          child: WatchDial(
            key: ValueKey(face),
            face: face,
            accent: Color(
              context.select<ThemeCubit, int>((cubit) => cubit.state.seed),
            ),
            dimmed: dimmed,
          ),
        ),
      ),
    );
  }
}
