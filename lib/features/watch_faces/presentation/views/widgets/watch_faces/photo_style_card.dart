import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../core/services/watch_link/domain/entities/watch_photo_layout.dart';
import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';
import '../../../bloc/watch_faces_bloc.dart';
import '../../../enums/photo_line.dart';
import '../../../enums/photo_text_colour.dart';
import 'face_upload_confirm.dart';
import 'photo_colour_row.dart';
import 'photo_preview.dart';
import 'photo_style_controls.dart';

/// Restyles the built-in photo face (slot 5 on the E500).
class PhotoStyleCard extends StatelessWidget {
  const PhotoStyleCard({required this.state, super.key});

  final WatchFacesState state;

  // What the card shows, greyed out, until the watch reports its own style.
  static const WatchPhotoLayout _sample = WatchPhotoLayout(
    timePosition: 1,
    topContent: 1,
    bottomContent: 4,
    textColor: 0xffff,
    pictureMd5: '',
    width: 0,
    height: 0,
    thumbWidth: 0,
    thumbHeight: 0,
    compression: 0,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final layout = state.overview?.layout;
    final shown = layout ?? _sample;
    final editable = layout != null && state.canAct;
    void send(WatchPhotoLayout next) =>
        context.read<WatchFacesBloc>().add(WatchFacesPhotoStyleChanged(next));

    return SettingsCard(
      key: const Key('watch_faces_photo_card'),
      divided: false,
      gap: 10,
      children: [
        Semantics(
          header: true,
          child: Text(
            LocaleKeys.features_watchFaces_photoStyle_title.tr(),
            key: const Key('watch_faces_photo_style'),
            style: theme.textTheme.titleSmall?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        // `.photo-top`: a column, gap 12, preview centred, controls stretched.
        Column(
          spacing: 12,
          children: [
            PhotoPreview(
              timeAtBottom: shown.timePosition == 1,
              above: PhotoLine.of(value: shown.topContent)?.label ?? '',
              below: PhotoLine.of(value: shown.bottomContent)?.label ?? '',
              colour: PhotoTextColour.displayOf(rgb565: shown.textColor),
            ),
            SizedBox(
              width: double.infinity,
              child: PhotoStyleControls(
                layout: shown,
                onChanged: editable ? send : null,
              ),
            ),
          ],
        ),
        PhotoColourRow(
          selected: layout?.textColor,
          onSelected: editable
              ? (colour) => send(shown.copyWith(textColor: colour.rgb565))
              : null,
        ),
        // `.button-pair`: gap 10, margin-top 10 on top of the card gap.
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                child: ProgressFillButton(
                  identifier: 'watch_faces_upload_photo_button',
                  label: LocaleKeys.features_watchFaces_uploadPhoto.tr(),
                  progress: state.uploadProgress ?? 0,
                  status: state.applyStatus,
                  onCancel: () => context.read<WatchFacesBloc>().add(
                    const WatchFacesUploadCancelled(),
                  ),
                  cancelIdentifier: 'watch_faces_cancel_upload_button',
                  onPressed: state.canUploadPhoto
                      ? () => unawaited(
                          FaceUploadConfirm.send(
                            context: context,
                            event: const WatchFacesPhotoUploadRequested(),
                          ),
                        )
                      : null,
                ),
              ),
              Expanded(
                // `.button-pair .primary-cta`: 42 high, 12.5px.
                child: Theme(
                  data: theme.copyWith(
                    filledButtonTheme: FilledButtonThemeData(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(64, 42),
                        textStyle: theme.textTheme.labelLarge?.copyWith(
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                  child: RaisedButton(
                    identifier: 'watch_faces_apply_photo_button',
                    label: LocaleKeys.features_watchFaces_photoStyle_apply.tr(),
                    onPressed: editable ? () => send(shown) : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
