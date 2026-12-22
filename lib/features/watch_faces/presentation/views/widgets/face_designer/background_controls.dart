import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../home/presentation/views/widgets/settings/settings_pill_button.dart';
import '../../../../domain/entities/face_background.dart';
import '../../../../domain/enums/face_fill.dart';
import '../../../../domain/enums/face_gradient_shape.dart';
import '../../../bloc/face_designer_cubit.dart';
import 'face_choice_control.dart';
import 'face_colour_control.dart';
import 'face_number_control.dart';

class BackgroundControls extends StatelessWidget {
  const BackgroundControls({required this.background, super.key});

  final FaceBackground background;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FaceDesignerCubit>();
    final photo = background.fill == FaceFill.photo;
    final gradient = background.fill == FaceFill.gradient;
    void change(String field, FaceBackground next) => cubit.edit(
      field: 'background_$field',
      design: cubit.state.design.copyWith(background: next),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FaceChoiceControl<FaceFill>(
          identifier: 'face_bg_fill',
          label: 'features.watchFaces.designer.labels.fill'.tr(),
          options: FaceFill.values,
          selected: background.fill,
          onSelected: (value) =>
              change('fill', background.copyWith(fill: value)),
        ),
        if (photo) ...[
          Padding(
            // `.part-panel .button-pair` margin 8 0.
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  child: SettingsPillButton(
                    identifier: 'face_bg_choose_photo',
                    label: 'features.watchFaces.editor.photo'.tr(),
                    onPressed: () => unawaited(cubit.pickPhoto()),
                  ),
                ),
                Expanded(
                  child: SettingsPillButton(
                    identifier: 'face_bg_remove_photo',
                    label: 'features.watchFaces.editor.removePhoto'.tr(),
                    onPressed: background.photo == null
                        ? null
                        : () => change(
                            'remove',
                            background.copyWith(photo: null),
                          ),
                  ),
                ),
              ],
            ),
          ),
          FaceNumberControl(
            identifier: 'face_bg_zoom',
            label: 'features.watchFaces.designer.labels.zoom'.tr(),
            value: background.zoom,
            min: 100,
            max: 300,
            step: 5,
            unit: '%',
            onChanged: (value) =>
                change('zoom', background.copyWith(zoom: value)),
          ),
          FaceNumberControl(
            identifier: 'face_bg_x',
            label: 'features.watchFaces.designer.labels.x'.tr(),
            value: background.x,
            min: -100,
            max: 100,
            onChanged: (value) => change('x', background.copyWith(x: value)),
          ),
          FaceNumberControl(
            identifier: 'face_bg_y',
            label: 'features.watchFaces.designer.labels.y'.tr(),
            value: background.y,
            min: -100,
            max: 100,
            onChanged: (value) => change('y', background.copyWith(y: value)),
          ),
          FaceNumberControl(
            identifier: 'face_bg_dim',
            label: 'features.watchFaces.designer.labels.dim'.tr(),
            value: background.dim,
            min: 0,
            max: 90,
            step: 5,
            unit: '%',
            onChanged: (value) =>
                change('dim', background.copyWith(dim: value)),
          ),
        ] else
          FaceColourControl(
            identifier: 'face_bg_colour',
            label: 'features.watchFaces.designer.labels.colour'.tr(),
            value: background.colour,
            automatic: false,
            onChanged: (value) =>
                change('colour', background.copyWith(colour: value)),
          ),
        if (gradient) ...[
          FaceColourControl(
            identifier: 'face_bg_end_colour',
            label: 'features.watchFaces.designer.labels.endColour'.tr(),
            value: background.endColour,
            automatic: false,
            onChanged: (value) =>
                change('endColour', background.copyWith(endColour: value)),
          ),
          FaceChoiceControl<FaceGradientShape>(
            identifier: 'face_bg_shape',
            label: 'features.watchFaces.designer.labels.direction'.tr(),
            options: FaceGradientShape.values,
            selected: background.shape,
            onSelected: (value) =>
                change('shape', background.copyWith(shape: value)),
          ),
          if (background.shape == FaceGradientShape.linear)
            FaceNumberControl(
              identifier: 'face_bg_angle',
              label: 'features.watchFaces.designer.labels.angle'.tr(),
              value: background.angle,
              min: 0,
              max: 355,
              step: 5,
              unit: '°',
              onChanged: (value) =>
                  change('angle', background.copyWith(angle: value)),
            ),
          FaceNumberControl(
            identifier: 'face_bg_start',
            label: 'features.watchFaces.designer.labels.gradientStart'.tr(),
            value: background.start,
            min: 0,
            max: 90,
            step: 5,
            unit: '%',
            onChanged: (value) =>
                change('start', background.copyWith(start: value)),
          ),
        ],
      ],
    );
  }
}
