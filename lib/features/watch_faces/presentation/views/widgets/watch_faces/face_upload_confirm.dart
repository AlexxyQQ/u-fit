import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/watch_faces_bloc.dart';

abstract final class FaceUploadConfirm {
  static Future<void> send({
    required BuildContext context,
    required WatchFacesUploadEvent event,
  }) async {
    final confirmed = await ModalService.showPopup<bool>(
      context: context,
      builder: (dialogContext) => AppPopupDialog(
        title: LocaleKeys.features_watchFaces_confirmTitle.tr(),
        content: Text(LocaleKeys.features_watchFaces_confirmBody.tr()),
        actions: [
          Semantics(
            identifier: 'watch_faces_confirm_cancel',
            child: TextButton(
              key: const Key('watch_faces_confirm_cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(LocaleKeys.features_watchFaces_confirmCancel.tr()),
            ),
          ),
          Semantics(
            identifier: 'watch_faces_confirm_accept',
            child: FilledButton(
              key: const Key('watch_faces_confirm_accept'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(LocaleKeys.features_watchFaces_confirmAccept.tr()),
            ),
          ),
        ],
      ),
    );
    if ((confirmed ?? false) && context.mounted) {
      context.read<WatchFacesBloc>().add(event);
    }
  }
}
