import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';
import 'face_control_row.dart';

class FaceChoiceControl<T extends Enum> extends StatelessWidget {
  const FaceChoiceControl({
    required this.identifier,
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String identifier;
  final String label;
  final List<T> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => FaceControlRow(
    child: SettingsSelectRow(
      label: label,
      // `.part-panel .select-row .seg-control` is 204 wide.
      segWidth: 204,
      trailing: SettingsSegControl<T>(
        identifier: identifier,
        options: [
          for (final option in options)
            (
              value: option,
              label: 'features.watchFaces.designer.options.${option.name}'.tr(),
            ),
        ],
        selected: selected,
        onChanged: onSelected,
      ),
    ),
  );
}
