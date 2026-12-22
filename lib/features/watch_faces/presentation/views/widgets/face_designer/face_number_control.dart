import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import 'face_control_row.dart';

class FaceNumberControl extends StatelessWidget {
  const FaceNumberControl({
    required this.identifier,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.unit = '',
    super.key,
  });

  final String identifier;
  final String label;
  final double value;
  final int min;
  final int max;
  final int step;
  final String unit;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => FaceControlRow(
    // `.scrub` padding 6 0 4.
    padding: const EdgeInsets.only(top: 6, bottom: 4),
    child: NumberScrub(
      identifier: identifier,
      label: label,
      value: value.round(),
      min: min,
      max: max,
      step: step,
      unit: unit,
      majorTick: switch (max - min) {
        >= 150 => 50,
        >= 60 => 20,
        >= 20 => 5,
        _ => 1,
      },
      onChanged: (next) => onChanged(next.toDouble()),
    ),
  );
}
