import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../app_settings/presentation/bloc/theme_cubit.dart';
import 'settings_card.dart';

class SeedColourCard extends StatelessWidget {
  const SeedColourCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colour = context.watch<ThemeCubit>().state;
    return SettingsCard(
      divided: false,
      gap: 14,
      children: [
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: Text(
                LocaleKeys.features_home_settings_you_colour.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              colour.colourName,
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        SeedPicker(
          identifier: 'settings_colour',
          selected: colour.seed,
          onSelected: (argb) =>
              unawaited(context.read<ThemeCubit>().changeSeed(argb: argb)),
        ),
      ],
    );
  }
}
