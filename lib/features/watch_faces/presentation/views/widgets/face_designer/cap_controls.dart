import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/face_designer_cubit.dart';
import 'face_colour_control.dart';
import 'face_number_control.dart';

class CapControls extends StatelessWidget {
  const CapControls({required this.size, required this.colour, super.key});

  final double size;
  final String colour;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FaceDesignerCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FaceNumberControl(
          identifier: 'face_cap_size',
          label: 'features.watchFaces.designer.labels.capSize'.tr(),
          value: size,
          min: 0,
          max: 24,
          onChanged: (value) => cubit.edit(
            field: 'cap_size',
            design: cubit.state.design.copyWith(capSize: value),
          ),
        ),
        if (size > 0)
          FaceColourControl(
            identifier: 'face_cap_colour',
            label: 'features.watchFaces.designer.labels.capColour'.tr(),
            value: colour,
            onChanged: (value) => cubit.edit(
              field: 'cap_colour',
              design: cubit.state.design.copyWith(capColour: value),
            ),
          ),
      ],
    );
  }
}
