import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/entities/face_design.dart';
import '../../../bloc/face_designer_cubit.dart';
import '../../../bloc/watch_faces_bloc.dart';
import '../../../enums/face_preset.dart';
import '../watch_faces/face_design_preview.dart';
import 'face_text_control.dart';

class StartControls extends StatelessWidget {
  const StartControls({required this.state, super.key});

  final FaceDesignerState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FaceDesignerCubit>();
    final theme = Theme.of(context);
    final saved = context.watch<WatchFacesBloc>().state.companionSlots;
    final side = MediaQuery.textScalerOf(context).scale(88);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FaceTextControl(
          identifier: 'face_name',
          label: 'features.watchFaces.editor.name'.tr(),
          value: state.design.name,
          maxLength: FaceDesign.maxNameLength,
          onChanged: (value) => cubit.edit(
            field: 'name',
            design: cubit.state.design.copyWith(name: value),
          ),
        ),
        Padding(
          // `.part-panel .card-title` margin 16 0 8.
          padding: const EdgeInsets.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            'features.watchFaces.designer.startFrom'.tr(),
            style: theme.textTheme.titleSmall?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final preset in FacePreset.values)
              SizedBox(
                width: side,
                child: SelectionTile(
                  identifier: 'face_preset_${preset.name}',
                  label: preset.label,
                  selected: state.preset == preset,
                  onTap: () => cubit.startFrom(
                    preset: preset,
                    name: state.freeName(
                      preset: preset,
                      base: preset == FacePreset.blank
                          ? const FaceDesign().name
                          : preset.label,
                      saved: saved,
                    ),
                  ),
                  child: SizedBox.square(
                    dimension: 64,
                    child: FaceDesignPreview(
                      design: preset.design,
                      accent: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
