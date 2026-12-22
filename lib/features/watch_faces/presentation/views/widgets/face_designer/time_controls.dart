import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/face_time.dart';
import '../../../../domain/enums/face_font.dart';
import '../../../../domain/enums/face_time_layout.dart';
import '../../../../domain/enums/face_weight.dart';
import '../../../bloc/face_designer_cubit.dart';
import 'box_controls.dart';
import 'face_choice_control.dart';
import 'face_colour_control.dart';
import 'face_number_control.dart';

class TimeControls extends StatelessWidget {
  const TimeControls({required this.time, super.key});

  final FaceTime time;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FaceDesignerCubit>();
    void change(String field, FaceTime next) => cubit.edit(
      field: 'time_$field',
      design: cubit.state.design.copyWith(time: next),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FaceChoiceControl<FaceTimeLayout>(
          identifier: 'face_time_layout',
          label: 'features.watchFaces.designer.labels.show'.tr(),
          options: FaceTimeLayout.values,
          selected: time.layout,
          onSelected: (value) => change('layout', time.copyWith(layout: value)),
        ),
        if (time.layout != FaceTimeLayout.hidden) ...[
          FaceNumberControl(
            identifier: 'face_time_size',
            label: 'features.watchFaces.designer.labels.size'.tr(),
            value: time.size,
            min: 8,
            max: 80,
            onChanged: (value) => change('size', time.copyWith(size: value)),
          ),
          FaceNumberControl(
            identifier: 'face_time_x',
            label: 'features.watchFaces.designer.labels.x'.tr(),
            value: time.x,
            min: -80,
            max: 80,
            onChanged: (value) => change('x', time.copyWith(x: value)),
          ),
          FaceNumberControl(
            identifier: 'face_time_y',
            label: 'features.watchFaces.designer.labels.y'.tr(),
            value: time.y,
            min: -80,
            max: 80,
            onChanged: (value) => change('y', time.copyWith(y: value)),
          ),
          FaceColourControl(
            identifier: 'face_time_colour',
            label: 'features.watchFaces.designer.labels.colour'.tr(),
            value: time.colour,
            onChanged: (value) =>
                change('colour', time.copyWith(colour: value)),
          ),
          FaceChoiceControl<FaceFont>(
            identifier: 'face_time_font',
            label: 'features.watchFaces.designer.labels.font'.tr(),
            options: FaceFont.values,
            selected: time.font,
            onSelected: (value) => change('font', time.copyWith(font: value)),
          ),
          FaceChoiceControl<FaceWeight>(
            identifier: 'face_time_weight',
            label: 'features.watchFaces.designer.labels.weight'.tr(),
            options: FaceWeight.values,
            selected: time.weight,
            onSelected: (value) =>
                change('weight', time.copyWith(weight: value)),
          ),
          FaceNumberControl(
            identifier: 'face_time_spacing',
            label: 'features.watchFaces.designer.labels.spacing'.tr(),
            value: time.spacing,
            min: 0,
            max: 12,
            onChanged: (value) =>
                change('spacing', time.copyWith(spacing: value)),
          ),
          if (time.layout == FaceTimeLayout.digits)
            BoxControls(
              box: time.box,
              pad: time.pad,
              boxColour: time.boxColour,
              line: time.line,
              lineColour: time.lineColour,
              onBox: (value) => change('box', time.copyWith(box: value)),
              onPad: (value) => change('pad', time.copyWith(pad: value)),
              onBoxColour: (value) =>
                  change('boxColour', time.copyWith(boxColour: value)),
              onLine: (value) => change('line', time.copyWith(line: value)),
              onLineColour: (value) =>
                  change('lineColour', time.copyWith(lineColour: value)),
            ),
        ],
      ],
    );
  }
}
