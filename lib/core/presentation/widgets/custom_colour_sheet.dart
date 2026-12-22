import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../config/constants/gen/locale_keys.g.dart';
import '../design/app_spacing.dart';
import '../modals/app_bottom_sheet.dart';

class CustomColourSheet extends StatefulWidget {
  const CustomColourSheet({required this.initial, super.key});

  final Color initial;

  @override
  State<CustomColourSheet> createState() => _CustomColourSheetState();
}

class _CustomColourSheetState extends State<CustomColourSheet> {
  late HSVColor _colour = HSVColor.fromColor(widget.initial);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppBottomSheet(
      title: LocaleKeys.common_colours_custom.tr(),
      actions: [
        Semantics(
          identifier: 'custom_colour_use',
          child: FilledButton(
            key: const Key('custom_colour_use'),
            onPressed: () =>
                Navigator.pop(context, _colour.toColor().toARGB32()),
            child: Text(LocaleKeys.common_colours_use.tr()),
          ),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Center(
            child: CircleAvatar(radius: 32, backgroundColor: _colour.toColor()),
          ),
          for (final (identifier, label, value, max, apply) in [
            (
              'custom_colour_hue',
              LocaleKeys.common_colours_hue,
              _colour.hue,
              360.0,
              _colour.withHue,
            ),
            (
              'custom_colour_saturation',
              LocaleKeys.common_colours_saturation,
              _colour.saturation,
              1.0,
              _colour.withSaturation,
            ),
            (
              'custom_colour_brightness',
              LocaleKeys.common_colours_brightness,
              _colour.value,
              1.0,
              _colour.withValue,
            ),
          ])
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(label.tr(), style: theme.textTheme.titleSmall),
                Semantics(
                  identifier: identifier,
                  label: label.tr(),
                  child: Slider(
                    key: Key(identifier),
                    value: value,
                    max: max,
                    onChanged: (next) => setState(() => _colour = apply(next)),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
