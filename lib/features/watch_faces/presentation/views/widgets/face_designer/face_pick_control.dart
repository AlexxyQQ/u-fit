import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';
import 'face_control_row.dart';

/// Mockup `pick`: a long list opened in a sheet. Option labels live under
/// `features.watchFaces.designer.<group>.<name>`.
class FacePickControl<T extends Enum> extends StatelessWidget {
  const FacePickControl({
    required this.identifier,
    required this.label,
    required this.group,
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String identifier;
  final String label;
  final String group;
  final List<T> options;
  final T selected;
  final ValueChanged<T> onSelected;

  String _label(T option) =>
      'features.watchFaces.designer.$group.${option.name}'.tr();

  @override
  Widget build(BuildContext context) => FaceControlRow(
    child: SettingsPickRow(
      identifier: identifier,
      label: label,
      value: _label(selected),
      onTap: () async {
        final picked = await showSettingsPicker<T>(
          context: context,
          title: label,
          options: [
            for (final option in options)
              (value: option, label: _label(option)),
          ],
          selected: selected,
        );
        if (picked != null) {
          onSelected(picked);
        }
      },
    ),
  );
}
