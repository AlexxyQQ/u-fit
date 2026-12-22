import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../domain/entities/face_marks.dart';
import '../../../../domain/enums/face_mark_style.dart';
import 'face_choice_control.dart';
import 'face_colour_control.dart';
import 'face_number_control.dart';
import 'face_switch_control.dart';

class MarksControls extends StatelessWidget {
  const MarksControls({
    required this.marks,
    required this.most,
    required this.onChanged,
    super.key,
  });

  final FaceMarks marks;
  final int most;
  final void Function(String field, FaceMarks marks) onChanged;

  @override
  Widget build(BuildContext context) {
    final lines = marks.style == FaceMarkStyle.lines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FaceChoiceControl<FaceMarkStyle>(
          identifier: 'face_marks_style',
          label: 'features.watchFaces.designer.labels.style'.tr(),
          options: FaceMarkStyle.values,
          selected: marks.style,
          onSelected: (value) =>
              onChanged('style', marks.copyWith(style: value)),
        ),
        if (marks.style != FaceMarkStyle.none) ...[
          FaceNumberControl(
            identifier: 'face_marks_count',
            label: 'features.watchFaces.designer.labels.count'.tr(),
            value: marks.count.toDouble(),
            min: 4,
            max: most,
            onChanged: (value) =>
                onChanged('count', marks.copyWith(count: value.round())),
          ),
          FaceNumberControl(
            identifier: 'face_marks_width',
            label: 'features.watchFaces.designer.labels.thickness'.tr(),
            value: marks.width,
            min: 1,
            max: 16,
            onChanged: (value) =>
                onChanged('width', marks.copyWith(width: value)),
          ),
          if (lines) ...[
            FaceNumberControl(
              identifier: 'face_marks_length',
              label: 'features.watchFaces.designer.labels.length'.tr(),
              value: marks.length,
              min: 1,
              max: 40,
              onChanged: (value) =>
                  onChanged('length', marks.copyWith(length: value)),
            ),
            FaceSwitchControl(
              identifier: 'face_marks_round',
              label: 'features.watchFaces.designer.labels.roundEnds'.tr(),
              value: marks.round,
              onChanged: (value) =>
                  onChanged('round', marks.copyWith(round: value)),
            ),
          ],
          FaceNumberControl(
            identifier: 'face_marks_inset',
            label: 'features.watchFaces.designer.labels.inset'.tr(),
            value: marks.inset,
            min: 0,
            max: 70,
            onChanged: (value) =>
                onChanged('inset', marks.copyWith(inset: value)),
          ),
          FaceSwitchControl(
            identifier: 'face_marks_bold',
            label: 'features.watchFaces.designer.labels.boldQuarters'.tr(),
            value: marks.bold,
            onChanged: (value) =>
                onChanged('bold', marks.copyWith(bold: value)),
          ),
          FaceNumberControl(
            identifier: 'face_marks_rings',
            label: 'features.watchFaces.designer.labels.rings'.tr(),
            value: marks.rings.toDouble(),
            min: 1,
            max: 4,
            onChanged: (value) =>
                onChanged('rings', marks.copyWith(rings: value.round())),
          ),
          if (marks.rings > 1)
            FaceNumberControl(
              identifier: 'face_marks_gap',
              label: 'features.watchFaces.designer.labels.ringGap'.tr(),
              value: marks.gap,
              min: 4,
              max: 30,
              onChanged: (value) =>
                  onChanged('gap', marks.copyWith(gap: value)),
            ),
          FaceNumberControl(
            identifier: 'face_marks_opacity',
            label: 'features.watchFaces.designer.labels.strength'.tr(),
            value: marks.opacity,
            min: 10,
            max: 100,
            step: 5,
            unit: '%',
            onChanged: (value) =>
                onChanged('opacity', marks.copyWith(opacity: value)),
          ),
          FaceColourControl(
            identifier: 'face_marks_colour',
            label: 'features.watchFaces.designer.labels.colour'.tr(),
            value: marks.colour,
            onChanged: (value) =>
                onChanged('colour', marks.copyWith(colour: value)),
          ),
        ],
      ],
    );
  }
}
