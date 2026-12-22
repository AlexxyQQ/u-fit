import 'package:flutter/material.dart';

import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';
import 'face_control_row.dart';

class FaceSwitchControl extends StatelessWidget {
  const FaceSwitchControl({
    required this.identifier,
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String identifier;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => FaceControlRow(
    child: SettingsSwitchRow(
      identifier: identifier,
      title: label,
      value: value,
      onChanged: onChanged,
    ),
  );
}
