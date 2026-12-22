import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';
import '../../../bloc/face_designer_cubit.dart';
import '../../../bloc/watch_faces_bloc.dart';
import '../watch_faces/face_design_preview.dart';

class DesignerHead extends StatelessWidget {
  const DesignerHead({
    required this.state,
    required this.previewSize,
    required this.stacked,
    super.key,
  });

  final FaceDesignerState state;
  final double previewSize;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final faces = context.watch<WatchFacesBloc>().state;
    final target = state.target(saved: faces.companionSlots);
    final saved = target?.design == state.design;
    final full = target == null && faces.freeSlot == null;
    final label = saved
        ? 'saved'
        : full
        ? 'full'
        : target == null
        ? 'save'
        : 'saveChanges';
    final preview = WatchPreview(
      size: previewSize,
      semanticLabel: state.design.name,
      child: FaceDesignPreview(
        design: state.design,
        accent: theme.colorScheme.primary,
      ),
    );
    final side = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          state.design.name,
          style: theme.textTheme.titleLarge?.copyWith(fontSize: 15),
        ),
        Text(
          state.preset != null
              ? 'features.watchFaces.designer.copyHint'.tr()
              : 'features.watchFaces.designer.tapHint'.tr(),
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 11.5,
            height: 1.45,
            color: theme.colorScheme.outline,
          ),
        ),
        SettingsPillButton(
          identifier: 'face_designer_undo',
          label: 'features.watchFaces.designer.undo'.tr(),
          onPressed: state.canUndo
              ? context.read<FaceDesignerCubit>().undo
              : null,
        ),
        SettingsPillButton(
          identifier: 'face_designer_save',
          label: 'features.watchFaces.designer.$label'.tr(),
          onPressed: saved || full
              ? null
              : () {
                  final save = context.read<FaceDesignerCubit>().prepareSave(
                    faces: faces,
                    accent: theme.colorScheme.primary,
                  );
                  if (save != null) {
                    context.read<WatchFacesBloc>().add(save);
                  }
                },
        ),
      ],
    );
    // `.dash-studio-preview`: a card with 12 padding, 16 between watch and side.
    return SettingsCard(
      divided: false,
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (stacked)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Center(child: preview),
              side,
            ],
          )
        else
          Row(
            spacing: AppSpacing.lg,
            children: [
              preview,
              Expanded(child: side),
            ],
          ),
      ],
    );
  }
}
