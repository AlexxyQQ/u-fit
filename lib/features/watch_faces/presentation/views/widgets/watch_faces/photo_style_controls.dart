import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/services/watch_link/domain/entities/watch_photo_layout.dart';
import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';
import '../../../enums/photo_line.dart';

/// Mockup `.photo-controls`: time position, then the line above and below.
class PhotoStyleControls extends StatelessWidget {
  const PhotoStyleControls({
    required this.layout,
    required this.onChanged,
    super.key,
  });

  final WatchPhotoLayout layout;

  /// Null while the style cannot be changed.
  final ValueChanged<WatchPhotoLayout>? onChanged;

  Future<void> _pick(
    BuildContext context, {
    required String title,
    required int current,
    required WatchPhotoLayout Function(int value) apply,
  }) async {
    final picked = await showSettingsPicker<int>(
      context: context,
      title: title,
      options: [
        for (final line in PhotoLine.values)
          (value: line.index, label: line.label),
      ],
      selected: current,
    );
    if (picked != null) {
      onChanged?.call(apply(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final above = LocaleKeys.features_watchFaces_photoStyle_above.tr();
    final below = LocaleKeys.features_watchFaces_photoStyle_below.tr();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSegControl<int>(
          identifier: 'watch_faces_photo_time',
          options: [
            (
              value: 0,
              label: LocaleKeys.features_watchFaces_photoStyle_timeTop.tr(),
            ),
            (
              value: 1,
              label: LocaleKeys.features_watchFaces_photoStyle_timeBottom.tr(),
            ),
          ],
          selected: layout.timePosition,
          onChanged: change == null
              ? null
              : (next) => change(layout.copyWith(timePosition: next)),
        ),
        SettingsPickRow(
          identifier: 'watch_faces_photo_top',
          label: above,
          value: PhotoLine.of(value: layout.topContent)?.label ?? '',
          valueMinWidth: 128,
          onTap: change == null
              ? null
              : () => _pick(
                  context,
                  title: above,
                  current: layout.topContent,
                  apply: (value) => layout.copyWith(topContent: value),
                ),
        ),
        SettingsPickRow(
          identifier: 'watch_faces_photo_bottom',
          label: below,
          value: PhotoLine.of(value: layout.bottomContent)?.label ?? '',
          valueMinWidth: 128,
          onTap: change == null
              ? null
              : () => _pick(
                  context,
                  title: below,
                  current: layout.bottomContent,
                  apply: (value) => layout.copyWith(bottomContent: value),
                ),
        ),
      ],
    );
  }
}
