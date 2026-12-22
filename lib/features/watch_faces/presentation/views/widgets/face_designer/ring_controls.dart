import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../domain/entities/face_ring.dart';
import '../../../../domain/enums/face_ring_look.dart';
import '../../../../domain/enums/face_ring_source.dart';
import 'face_choice_control.dart';
import 'face_colour_control.dart';
import 'face_number_control.dart';
import 'face_pick_control.dart';
import 'face_switch_control.dart';

class RingControls extends StatelessWidget {
  const RingControls({required this.ring, required this.onChanged, super.key});

  final FaceRing ring;
  final void Function(String field, FaceRing ring) onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FacePickControl<FaceRingSource>(
        identifier: 'face_ring_source',
        label: 'features.watchFaces.designer.labels.shows'.tr(),
        // ignore: avoid_hardcoded_strings_in_widgets
        group: 'shows',
        options: FaceRingSource.values,
        selected: ring.source,
        onSelected: (value) =>
            onChanged('source', ring.copyWith(source: value)),
      ),
      if (ring.source != FaceRingSource.none) ...[
        FaceChoiceControl<FaceRingLook>(
          identifier: 'face_ring_look',
          label: 'features.watchFaces.designer.labels.look'.tr(),
          options: FaceRingLook.values,
          selected: ring.look,
          onSelected: (value) => onChanged('look', ring.copyWith(look: value)),
        ),
        FaceNumberControl(
          identifier: 'face_ring_radius',
          label: 'features.watchFaces.designer.labels.size'.tr(),
          value: ring.radius,
          min: 10,
          max: 98,
          onChanged: (value) =>
              onChanged('radius', ring.copyWith(radius: value)),
        ),
        FaceNumberControl(
          identifier: 'face_ring_width',
          label: 'features.watchFaces.designer.labels.thickness'.tr(),
          value: ring.width,
          min: 1,
          max: 24,
          onChanged: (value) => onChanged('width', ring.copyWith(width: value)),
        ),
        FaceNumberControl(
          identifier: 'face_ring_start',
          label: 'features.watchFaces.designer.labels.startsAt'.tr(),
          value: ring.start,
          min: 0,
          max: 355,
          step: 5,
          unit: '°',
          onChanged: (value) => onChanged('start', ring.copyWith(start: value)),
        ),
        FaceColourControl(
          identifier: 'face_ring_colour',
          label: 'features.watchFaces.designer.labels.colour'.tr(),
          value: ring.colour,
          onChanged: (value) =>
              onChanged('colour', ring.copyWith(colour: value)),
        ),
        FaceSwitchControl(
          identifier: 'face_ring_track',
          label: 'features.watchFaces.designer.labels.track'.tr(),
          value: ring.track,
          onChanged: (value) => onChanged('track', ring.copyWith(track: value)),
        ),
        if (ring.track)
          FaceColourControl(
            identifier: 'face_ring_track_colour',
            label: 'features.watchFaces.designer.labels.trackColour'.tr(),
            value: ring.trackColour,
            onChanged: (value) =>
                onChanged('trackColour', ring.copyWith(trackColour: value)),
          ),
      ],
    ],
  );
}
