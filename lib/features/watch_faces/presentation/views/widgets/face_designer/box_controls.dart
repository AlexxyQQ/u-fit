import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../domain/enums/face_box.dart';
import 'face_choice_control.dart';
import 'face_colour_control.dart';
import 'face_number_control.dart';

class BoxControls extends StatelessWidget {
  const BoxControls({
    required this.box,
    required this.pad,
    required this.boxColour,
    required this.line,
    required this.lineColour,
    required this.onBox,
    required this.onPad,
    required this.onBoxColour,
    required this.onLine,
    required this.onLineColour,
    super.key,
  });

  final FaceBox box;
  final double pad;
  final String boxColour;
  final double line;
  final String lineColour;
  final ValueChanged<FaceBox> onBox;
  final ValueChanged<double> onPad;
  final ValueChanged<String> onBoxColour;
  final ValueChanged<double> onLine;
  final ValueChanged<String> onLineColour;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FaceChoiceControl<FaceBox>(
        identifier: 'face_box',
        label: 'features.watchFaces.designer.labels.box'.tr(),
        options: FaceBox.values,
        selected: box,
        onSelected: onBox,
      ),
      if (box != FaceBox.none) ...[
        FaceNumberControl(
          identifier: 'face_box_pad',
          label: 'features.watchFaces.designer.labels.boxPadding'.tr(),
          value: pad,
          min: 0,
          max: 30,
          onChanged: onPad,
        ),
        FaceColourControl(
          identifier: 'face_box_colour',
          label: 'features.watchFaces.designer.labels.boxColour'.tr(),
          value: boxColour,
          onChanged: onBoxColour,
        ),
        FaceNumberControl(
          identifier: 'face_box_line',
          label: 'features.watchFaces.designer.labels.outline'.tr(),
          value: line,
          min: 0,
          max: 6,
          onChanged: onLine,
        ),
        if (line > 0)
          FaceColourControl(
            identifier: 'face_box_line_colour',
            label: 'features.watchFaces.designer.labels.outlineColour'.tr(),
            value: lineColour,
            onChanged: onLineColour,
          ),
      ],
    ],
  );
}
