import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../domain/entities/face_design.dart';
import '../../../../domain/entities/face_text.dart';
import '../../../../domain/enums/face_font.dart';
import '../../../../domain/enums/face_info_source.dart';
import '../../../../domain/enums/face_weight.dart';
import 'box_controls.dart';
import 'face_choice_control.dart';
import 'face_colour_control.dart';
import 'face_number_control.dart';
import 'face_pick_control.dart';
import 'face_switch_control.dart';
import 'face_text_control.dart';

class SlotTextControls extends StatelessWidget {
  const SlotTextControls({
    required this.slot,
    required this.onChanged,
    super.key,
  });

  final FaceText slot;
  final void Function(String field, FaceText slot) onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FacePickControl<FaceInfoSource>(
        identifier: 'face_text_source',
        label: 'features.watchFaces.designer.labels.shows'.tr(),
        // ignore: avoid_hardcoded_strings_in_widgets
        group: 'shows',
        options: FaceInfoSource.values,
        selected: slot.source,
        onSelected: (value) =>
            onChanged('source', slot.copyWith(source: value)),
      ),
      if (slot.source != FaceInfoSource.none) ...[
        if (slot.source == FaceInfoSource.text)
          FaceTextControl(
            identifier: 'face_text_value',
            label: 'features.watchFaces.designer.labels.yourText'.tr(),
            value: slot.text,
            maxLength: FaceDesign.maxTextLength,
            onChanged: (value) => onChanged('text', slot.copyWith(text: value)),
          ),
        if (slot.source.hasUnit)
          FaceSwitchControl(
            identifier: 'face_text_unit',
            label: 'features.watchFaces.designer.labels.unit'.tr(),
            value: slot.unit,
            onChanged: (value) => onChanged('unit', slot.copyWith(unit: value)),
          ),
        FaceNumberControl(
          identifier: 'face_text_size',
          label: 'features.watchFaces.designer.labels.size'.tr(),
          value: slot.size,
          min: 6,
          max: 48,
          onChanged: (value) => onChanged('size', slot.copyWith(size: value)),
        ),
        FaceNumberControl(
          identifier: 'face_text_x',
          label: 'features.watchFaces.designer.labels.x'.tr(),
          value: slot.x,
          min: -90,
          max: 90,
          onChanged: (value) => onChanged('x', slot.copyWith(x: value)),
        ),
        FaceNumberControl(
          identifier: 'face_text_y',
          label: 'features.watchFaces.designer.labels.y'.tr(),
          value: slot.y,
          min: -90,
          max: 90,
          onChanged: (value) => onChanged('y', slot.copyWith(y: value)),
        ),
        FaceColourControl(
          identifier: 'face_text_colour',
          label: 'features.watchFaces.designer.labels.colour'.tr(),
          value: slot.colour,
          onChanged: (value) =>
              onChanged('colour', slot.copyWith(colour: value)),
        ),
        FaceChoiceControl<FaceFont>(
          identifier: 'face_text_font',
          label: 'features.watchFaces.designer.labels.font'.tr(),
          options: FaceFont.values,
          selected: slot.font,
          onSelected: (value) => onChanged('font', slot.copyWith(font: value)),
        ),
        FaceChoiceControl<FaceWeight>(
          identifier: 'face_text_weight',
          label: 'features.watchFaces.designer.labels.weight'.tr(),
          options: FaceWeight.values,
          selected: slot.weight,
          onSelected: (value) =>
              onChanged('weight', slot.copyWith(weight: value)),
        ),
        FaceNumberControl(
          identifier: 'face_text_spacing',
          label: 'features.watchFaces.designer.labels.spacing'.tr(),
          value: slot.spacing,
          min: 0,
          max: 8,
          onChanged: (value) =>
              onChanged('spacing', slot.copyWith(spacing: value)),
        ),
        BoxControls(
          box: slot.box,
          pad: slot.pad,
          boxColour: slot.boxColour,
          line: slot.line,
          lineColour: slot.lineColour,
          onBox: (value) => onChanged('box', slot.copyWith(box: value)),
          onPad: (value) => onChanged('pad', slot.copyWith(pad: value)),
          onBoxColour: (value) =>
              onChanged('boxColour', slot.copyWith(boxColour: value)),
          onLine: (value) => onChanged('line', slot.copyWith(line: value)),
          onLineColour: (value) =>
              onChanged('lineColour', slot.copyWith(lineColour: value)),
        ),
      ],
    ],
  );
}
