import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../core/presentation/widgets/custom_colour_sheet.dart';
import '../../../../../../core/presentation/widgets/seed_swatch.dart';
import '../../../../domain/entities/face_design.dart';
import '../../../rendering/face_design_painter.dart';
import 'face_control_row.dart';

class FaceColourControl extends StatelessWidget {
  const FaceColourControl({
    required this.identifier,
    required this.label,
    required this.value,
    required this.onChanged,
    this.automatic = true,
    super.key,
  });

  static const Map<String, String> _presets = {
    '#ffffff': 'white',
    '#000000': 'black',
    '#ff3b30': 'red',
    '#34c759': 'green',
    '#0a84ff': 'blue',
    '#ffd60a': 'yellow',
  };

  static const double _dot = 28;
  static const Size _hit = Size(34, 44);

  final String identifier;
  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final bool automatic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final painter = FaceDesignPainter(
      design: const FaceDesign(),
      accent: scheme.primary,
    );
    final names = {
      if (automatic)
        'auto': 'features.watchFaces.designer.colours.automatic'.tr(),
      'accent': 'features.watchFaces.designer.colours.accent'.tr(),
      for (final preset in _presets.entries)
        preset.key: 'features.watchFaces.photoStyle.${preset.value}'.tr(),
    };
    final custom = !names.containsKey(value);
    return FaceControlRow(
      // `.colour-row` padding 10 0 14; the 44 high dots carry 8 of each side.
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(fontSize: 13),
                ),
              ),
              Text(
                names[value] ?? value.toUpperCase(),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              for (final (index, entry) in names.entries.indexed)
                SeedSwatch(
                  identifier: '${identifier}_$index',
                  label: entry.value,
                  selected: entry.key == value,
                  diameter: _dot,
                  hit: _hit,
                  color: entry.key == 'auto'
                      ? scheme.outline
                      : painter.colourOf(value: entry.key),
                  onTap: () => onChanged(entry.key),
                ),
              SeedSwatch(
                identifier: '${identifier}_custom',
                label: LocaleKeys.common_colours_custom.tr(),
                selected: custom,
                diameter: _dot,
                hit: _hit,
                color: custom ? painter.colourOf(value: value) : null,
                onTap: () => unawaited(
                  ModalService.showSheet<int>(
                    context: context,
                    builder: (_) => CustomColourSheet(
                      initial: painter.colourOf(value: value),
                    ),
                  ).then((argb) {
                    if (argb != null) {
                      final rgb = (argb & 0xffffff)
                          .toRadixString(16)
                          .padLeft(6, '0');
                      onChanged('#$rgb');
                    }
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
