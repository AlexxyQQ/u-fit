import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../config/constants/gen/locale_keys.g.dart';
import '../design/app_spacing.dart';
import '../design/enums/seed_preset.dart';
import '../modals/modal_service.dart';
import 'custom_colour_sheet.dart';
import 'seed_swatch.dart';

class SeedPicker extends StatelessWidget {
  const SeedPicker({
    required this.identifier,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String identifier;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final custom = SeedPreset.values.every((preset) => preset.argb != selected);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      runSpacing: AppSpacing.xs,
      children: [
        for (final preset in SeedPreset.values)
          SeedSwatch(
            identifier: '${identifier}_${preset.name}',
            label: preset.title,
            selected: preset.argb == selected,
            color: Color(preset.argb),
            onTap: () => onSelected(preset.argb),
          ),
        SeedSwatch(
          identifier: '${identifier}_custom',
          label: LocaleKeys.common_colours_custom.tr(),
          selected: custom,
          color: custom ? Color(selected) : null,
          onTap: () => unawaited(_pick(context)),
        ),
      ],
    );
  }

  Future<void> _pick(BuildContext context) async {
    final argb = await ModalService.showSheet<int>(
      context: context,
      builder: (_) => CustomColourSheet(initial: Color(selected)),
    );
    if (argb != null) {
      onSelected(argb);
    }
  }
}
