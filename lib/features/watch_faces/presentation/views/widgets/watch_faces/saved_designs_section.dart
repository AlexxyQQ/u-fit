import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';
import '../../../bloc/watch_faces_bloc.dart';
import 'saved_design_row.dart';

class SavedDesignsSection extends StatelessWidget {
  const SavedDesignsSection({
    required this.state,
    required this.onEdit,
    super.key,
  });

  final WatchFacesState state;
  final ValueChanged<int> onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            LocaleKeys.features_watchFaces_faces_savedTitle.tr(),
            style: theme.textTheme.titleSmall,
          ),
        ),
        SettingsFootNote(LocaleKeys.features_watchFaces_faces_savedNote.tr()),
        if (state.isReady &&
            state.overview != null &&
            !state.supportsCustomFace)
          SettingsFootNote('features.watchFaces.editor.unsupported'.tr()),
        SettingsCard(
          children: [
            if (state.companionSlots.isEmpty)
              KeyedSubtree(
                key: const Key('watch_faces_saved_empty'),
                child: SettingsFootNote(
                  LocaleKeys.features_watchFaces_faces_savedEmpty.tr(),
                ),
              )
            else
              for (final saved in state.companionSlots)
                SavedDesignRow(
                  saved: saved,
                  onWatch: state.isOnWatch(saved: saved),
                  canApply: state.canAct && state.supportsCustomFace,
                  onEdit: () => onEdit(saved.slot),
                ),
          ],
        ),
      ],
    );
  }
}
