import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../bloc/watch_faces_bloc.dart';
import '../../../enums/face_slot_kind.dart';
import '../../../enums/photo_line.dart';
import '../../../enums/photo_text_colour.dart';
import 'face_design_preview.dart';
import 'face_slot_tile.dart';
import 'photo_preview.dart';

/// Mockup `.slot-grid`: four equal columns, gap 8, rows as tall as their tallest tile.
class FaceSlotGrid extends StatelessWidget {
  const FaceSlotGrid({required this.state, super.key});

  final WatchFacesState state;

  @override
  Widget build(BuildContext context) {
    // Large text needs the room, so it drops to three columns.
    final columns = MediaQuery.textScalerOf(context).scale(10) > 13 ? 3 : 4;
    final current = state.isReady ? state.overview?.currentSlot : null;
    final count = max(WatchFacesState.knownSlots, current ?? 0);
    final accent = Theme.of(context).colorScheme.primary;
    final photoLayout = state.photoLayout;
    return Column(
      spacing: 8,
      children: [
        for (var first = 1; first <= count; first += columns)
          IntrinsicHeight(
            child: Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var slot = first; slot < first + columns; slot++)
                  Expanded(
                    child: slot > count
                        ? const SizedBox.shrink()
                        : Semantics(
                            label: LocaleKeys.features_watchFaces_slot.tr(
                              namedArgs: {'slot': '$slot'},
                            ),
                            child: FaceSlotTile(
                              identifier: 'watch_faces_slot_$slot',
                              label: FaceSlotKind.of(
                                slot: slot,
                              ).label(current: slot == current),
                              icon: FaceSlotKind.of(slot: slot).icon,
                              artwork: FaceSlotKind.artwork(slot: slot),
                              preview: switch (FaceSlotKind.of(slot: slot)) {
                                FaceSlotKind.builtIn => null,
                                FaceSlotKind.photo => PhotoPreview(
                                  timeAtBottom: photoLayout.timePosition == 1,
                                  above:
                                      PhotoLine.of(
                                        value: photoLayout.topContent,
                                      )?.label ??
                                      '',
                                  below:
                                      PhotoLine.of(
                                        value: photoLayout.bottomContent,
                                      )?.label ??
                                      '',
                                  colour: PhotoTextColour.displayOf(
                                    rgb565: photoLayout.textColor,
                                  ),
                                  diameter: FaceSlotTile.dialSize,
                                  rim: 0,
                                  photo: state.uploadedPhoto,
                                  photoWidth: photoLayout.thumbWidth,
                                  photoHeight: photoLayout.thumbHeight,
                                ),
                                FaceSlotKind.design => FaceDesignPreview(
                                  design: state.slot7Design,
                                  accent: accent,
                                ),
                              },
                              artworkLabel: FaceSlotKind.of(
                                slot: slot,
                              ).artworkLabel(slot: slot),
                              selected: slot == current,
                              onTap: () {
                                if (state.canAct && state.overview != null) {
                                  context.read<WatchFacesBloc>().add(
                                    WatchFacesSlotSelected(slot),
                                  );
                                }
                              },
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
