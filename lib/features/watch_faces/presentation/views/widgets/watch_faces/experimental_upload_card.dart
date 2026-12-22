import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/watch_faces_bloc.dart';
import 'face_upload_confirm.dart';

class ExperimentalUploadCard extends StatelessWidget {
  const ExperimentalUploadCard({required this.state, super.key});

  final WatchFacesState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    LocaleKeys.features_watchFaces_experimentalTitle.tr(),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                TagPill(
                  label: LocaleKeys.features_watchFaces_faces_experimental.tr(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(LocaleKeys.features_watchFaces_experimentalBody.tr()),
            const SizedBox(height: AppSpacing.md),
            ProgressFillButton(
              identifier: 'watch_faces_upload_file_button',
              label: LocaleKeys.features_watchFaces_uploadFile.tr(),
              progress: state.uploadProgress ?? 0,
              status: state.applyStatus,
              onPressed: state.canAct
                  ? () => unawaited(
                      FaceUploadConfirm.send(
                        context: context,
                        event: const WatchFacesFileUploadRequested(),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
