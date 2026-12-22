import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/face_designer_cubit.dart';
import '../../../bloc/watch_faces_bloc.dart';

class DesignerApplyBar extends StatelessWidget {
  const DesignerApplyBar({
    required this.state,
    required this.onPrevious,
    super.key,
  });

  final FaceDesignerState state;
  final VoidCallback onPrevious;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final faces = context.watch<WatchFacesBloc>().state;
    final target = state.target(saved: faces.companionSlots);
    final full = target == null && faces.freeSlot == null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (faces.isReady &&
            faces.overview != null &&
            !faces.supportsCustomFace)
          Text(
            'features.watchFaces.editor.unsupported'.tr(),
            style: theme.textTheme.bodySmall,
          ),
        const SizedBox(height: AppSpacing.xs),
        ProgressFillButton(
          identifier: 'face_designer_apply_button',
          label: faces.isReady
              ? 'common.words.apply'.tr()
              : 'features.watchFaces.designer.offline'.tr(),
          progress: faces.uploadProgress ?? 0,
          status: faces.applyStatus,
          onCancel: () => context.read<WatchFacesBloc>().add(
            const WatchFacesUploadCancelled(),
          ),
          cancelIdentifier: 'face_designer_cancel_upload',
          onPressed: faces.canAct && faces.supportsCustomFace && !full
              ? () {
                  final save = context.read<FaceDesignerCubit>().prepareSave(
                    faces: faces,
                    accent: theme.colorScheme.primary,
                    apply: true,
                  );
                  if (save != null) {
                    context.read<WatchFacesBloc>().add(save);
                  }
                }
              : null,
        ),
        Semantics(
          identifier: 'face_designer_previous',
          child: TextButton(
            key: const Key('face_designer_previous'),
            onPressed: faces.isUploading ? null : onPrevious,
            child: Text('features.watchFaces.designer.previousStudio'.tr()),
          ),
        ),
      ],
    );
  }
}
