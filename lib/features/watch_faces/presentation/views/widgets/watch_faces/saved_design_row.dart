import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';
import '../../../../domain/entities/companion_face_slot.dart';
import '../../../bloc/watch_faces_bloc.dart';
import 'face_design_preview.dart';

class SavedDesignRow extends StatelessWidget {
  const SavedDesignRow({
    required this.saved,
    required this.onWatch,
    required this.canApply,
    required this.onEdit,
    super.key,
  });

  final CompanionFaceSlot saved;
  final bool onWatch;
  final bool canApply;
  final VoidCallback onEdit;

  Future<void> _confirmDelete({
    required BuildContext context,
    required String name,
  }) async {
    final confirmed = await ModalService.showPopup<bool>(
      context: context,
      builder: (dialogContext) => AppPopupDialog(
        title: LocaleKeys.features_watchFaces_faces_deleteTitle.tr(),
        content: Text(
          LocaleKeys.features_watchFaces_faces_deleteBody.tr(
            namedArgs: {'name': name},
          ),
        ),
        actions: [
          Semantics(
            identifier: 'watch_faces_delete_cancel',
            child: TextButton(
              key: const Key('watch_faces_delete_cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(LocaleKeys.features_watchFaces_confirmCancel.tr()),
            ),
          ),
          Semantics(
            identifier: 'watch_faces_delete_accept',
            child: FilledButton(
              key: const Key('watch_faces_delete_accept'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                LocaleKeys.features_watchFaces_faces_deleteAccept.tr(),
              ),
            ),
          ),
        ],
      ),
    );
    if ((confirmed ?? false) && context.mounted) {
      context.read<WatchFacesBloc>().add(
        WatchFacesCompanionSlotDeleted(saved.slot),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final design = saved.design;
    final slot = saved.slot;
    final name = saved.name.trim().isEmpty
        ? 'features.watchFaces.editor.unnamed'.tr()
        : saved.name;
    final title = Text(
      name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleSmall,
    );
    final edit = design == null
        ? title
        : Semantics(
            identifier: 'companion_face_slot_edit_$slot',
            button: true,
            label: LocaleKeys.features_watchFaces_faces_edit.tr(
              namedArgs: {'name': name},
            ),
            excludeSemantics: true,
            onTap: onEdit,
            child: InkWell(
              key: Key('companion_face_slot_edit_$slot'),
              onTap: onEdit,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: title,
                ),
              ),
            ),
          );
    final apply = SettingsPillButton(
      identifier: 'companion_face_slot_apply_$slot',
      label: onWatch
          ? LocaleKeys.features_watchFaces_faces_onWatch.tr()
          : 'features.watchFaces.companionSlots.apply'.tr(),
      onPressed: canApply && !onWatch
          ? () => context.read<WatchFacesBloc>().add(
              WatchFacesCompanionSlotApplied(slot),
            )
          : null,
    );
    final remove = Semantics(
      identifier: 'companion_face_slot_delete_$slot',
      child: IconButton(
        key: Key('companion_face_slot_delete_$slot'),
        tooltip: LocaleKeys.features_watchFaces_faces_delete.tr(
          namedArgs: {'name': name},
        ),
        // `.icon-btn` 36 x 44, muted 18 glyph.
        style: IconButton.styleFrom(
          minimumSize: const Size(36, 44),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        color: theme.colorScheme.outline,
        iconSize: 18,
        icon: const Icon(Icons.close),
        onPressed: () =>
            unawaited(_confirmDelete(context: context, name: name)),
      ),
    );
    // Large text leaves no room for the name beside the buttons, so they drop
    // under it.
    final stacked = MediaQuery.textScalerOf(context).scale(10) > 13;
    final dial = SizedBox.square(
      dimension: 44,
      child: ExcludeSemantics(
        child: design == null
            ? CircleAvatar(
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.watch_outlined),
              )
            : FaceDesignPreview(
                design: design,
                accent: theme.colorScheme.primary,
              ),
      ),
    );
    // `.saved-row`: gap 12, padding 10 0, 44 dial.
    return Padding(
      key: Key('companion_face_slot_$slot'),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: stacked
          ? Row(
              spacing: 12,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                dial,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      edit,
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        children: [apply, remove],
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Row(
              spacing: 12,
              children: [
                dial,
                Expanded(child: edit),
                apply,
                remove,
              ],
            ),
    );
  }
}
