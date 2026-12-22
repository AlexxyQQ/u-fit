import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/face_disc.dart';
import '../../../bloc/face_designer_cubit.dart';
import 'face_colour_control.dart';
import 'face_number_control.dart';

class DiscControls extends StatelessWidget {
  const DiscControls({required this.disc, super.key});

  final FaceDisc disc;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FaceDesignerCubit>();
    void change(String field, FaceDisc next) => cubit.edit(
      field: 'disc_$field',
      design: cubit.state.design.copyWith(disc: next),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FaceNumberControl(
          identifier: 'face_disc_size',
          label: 'features.watchFaces.designer.labels.discSize'.tr(),
          value: disc.size,
          min: 0,
          max: 98,
          onChanged: (value) => change('size', disc.copyWith(size: value)),
        ),
        if (disc.size > 0) ...[
          FaceNumberControl(
            identifier: 'face_disc_y',
            label: 'features.watchFaces.designer.labels.discY'.tr(),
            value: disc.y,
            min: -80,
            max: 80,
            onChanged: (value) => change('y', disc.copyWith(y: value)),
          ),
          FaceColourControl(
            identifier: 'face_disc_colour',
            label: 'features.watchFaces.designer.labels.discColour'.tr(),
            value: disc.colour,
            onChanged: (value) =>
                change('colour', disc.copyWith(colour: value)),
          ),
          FaceNumberControl(
            identifier: 'face_disc_line',
            label: 'features.watchFaces.designer.labels.discLine'.tr(),
            value: disc.line,
            min: 0,
            max: 10,
            onChanged: (value) => change('line', disc.copyWith(line: value)),
          ),
          if (disc.line > 0)
            FaceColourControl(
              identifier: 'face_disc_line_colour',
              label: 'features.watchFaces.designer.labels.outlineColour'.tr(),
              value: disc.lineColour,
              onChanged: (value) =>
                  change('lineColour', disc.copyWith(lineColour: value)),
            ),
        ],
      ],
    );
  }
}
