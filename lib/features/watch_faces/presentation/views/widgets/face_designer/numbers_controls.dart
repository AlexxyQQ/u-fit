import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/face_numbers.dart';
import '../../../../domain/enums/face_font.dart';
import '../../../../domain/enums/face_number_script.dart';
import '../../../../domain/enums/face_number_set.dart';
import '../../../../domain/enums/face_weight.dart';
import '../../../bloc/face_designer_cubit.dart';
import 'face_choice_control.dart';
import 'face_colour_control.dart';
import 'face_number_control.dart';
import 'face_switch_control.dart';

class NumbersControls extends StatelessWidget {
  const NumbersControls({required this.numbers, super.key});

  final FaceNumbers numbers;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FaceDesignerCubit>();
    void change(String field, FaceNumbers next) => cubit.edit(
      field: 'numbers_$field',
      design: cubit.state.design.copyWith(numbers: next),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FaceChoiceControl<FaceNumberSet>(
          identifier: 'face_numbers_show',
          label: 'features.watchFaces.designer.labels.show'.tr(),
          options: FaceNumberSet.values,
          selected: numbers.show,
          onSelected: (value) => change('show', numbers.copyWith(show: value)),
        ),
        if (numbers.show != FaceNumberSet.none) ...[
          FaceChoiceControl<FaceNumberScript>(
            identifier: 'face_numbers_script',
            label: 'features.watchFaces.designer.labels.style'.tr(),
            options: FaceNumberScript.values,
            selected: numbers.script,
            onSelected: (value) =>
                change('script', numbers.copyWith(script: value)),
          ),
          FaceNumberControl(
            identifier: 'face_numbers_size',
            label: 'features.watchFaces.designer.labels.size'.tr(),
            value: numbers.size,
            min: 6,
            max: 36,
            onChanged: (value) => change('size', numbers.copyWith(size: value)),
          ),
          FaceNumberControl(
            identifier: 'face_numbers_inset',
            label: 'features.watchFaces.designer.labels.inset'.tr(),
            value: numbers.inset,
            min: 6,
            max: 70,
            onChanged: (value) =>
                change('inset', numbers.copyWith(inset: value)),
          ),
          FaceSwitchControl(
            identifier: 'face_numbers_turn',
            label: 'features.watchFaces.designer.labels.turn'.tr(),
            value: numbers.turn,
            onChanged: (value) => change('turn', numbers.copyWith(turn: value)),
          ),
          FaceColourControl(
            identifier: 'face_numbers_colour',
            label: 'features.watchFaces.designer.labels.colour'.tr(),
            value: numbers.colour,
            onChanged: (value) =>
                change('colour', numbers.copyWith(colour: value)),
          ),
          FaceChoiceControl<FaceFont>(
            identifier: 'face_numbers_font',
            label: 'features.watchFaces.designer.labels.font'.tr(),
            options: FaceFont.values,
            selected: numbers.font,
            onSelected: (value) =>
                change('font', numbers.copyWith(font: value)),
          ),
          FaceChoiceControl<FaceWeight>(
            identifier: 'face_numbers_weight',
            label: 'features.watchFaces.designer.labels.weight'.tr(),
            options: FaceWeight.values,
            selected: numbers.weight,
            onSelected: (value) =>
                change('weight', numbers.copyWith(weight: value)),
          ),
        ],
      ],
    );
  }
}
