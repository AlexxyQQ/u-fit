import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../domain/entities/face_hand.dart';
import '../../../../domain/enums/face_hand_shape.dart';
import 'face_colour_control.dart';
import 'face_number_control.dart';
import 'face_pick_control.dart';
import 'face_switch_control.dart';

class HandControls extends StatelessWidget {
  const HandControls({required this.hand, required this.onChanged, super.key});

  final FaceHand hand;
  final void Function(String field, FaceHand hand) onChanged;

  @override
  Widget build(BuildContext context) {
    final shape = hand.shape;
    // A dot has no body to extend past the centre.
    final hasTail = !const [
      FaceHandShape.none,
      FaceHandShape.dot,
      FaceHandShape.number,
    ].contains(shape);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FacePickControl<FaceHandShape>(
          identifier: 'face_hand_shape',
          label: 'features.watchFaces.designer.labels.shape'.tr(),
          // ignore: avoid_hardcoded_strings_in_widgets
          group: 'shapes',
          options: FaceHandShape.values,
          selected: shape,
          onSelected: (value) =>
              onChanged('shape', hand.copyWith(shape: value)),
        ),
        if (shape != FaceHandShape.none) ...[
          FaceNumberControl(
            identifier: 'face_hand_length',
            label: 'features.watchFaces.designer.labels.length'.tr(),
            value: hand.length,
            min: 10,
            max: 96,
            onChanged: (value) =>
                onChanged('length', hand.copyWith(length: value)),
          ),
          FaceNumberControl(
            identifier: 'face_hand_width',
            label: 'features.watchFaces.designer.labels.width'.tr(),
            value: hand.width,
            min: 1,
            max: 40,
            onChanged: (value) =>
                onChanged('width', hand.copyWith(width: value)),
          ),
          if (hasTail)
            FaceNumberControl(
              identifier: 'face_hand_tail',
              label: 'features.watchFaces.designer.labels.tail'.tr(),
              value: hand.tail,
              min: 0,
              max: 40,
              onChanged: (value) =>
                  onChanged('tail', hand.copyWith(tail: value)),
            ),
          if (shape == FaceHandShape.baton)
            FaceNumberControl(
              identifier: 'face_hand_round',
              label: 'features.watchFaces.designer.labels.cornerRound'.tr(),
              value: hand.round,
              min: 0,
              max: 20,
              onChanged: (value) =>
                  onChanged('round', hand.copyWith(round: value)),
            ),
          FaceSwitchControl(
            identifier: 'face_hand_hollow',
            label: 'features.watchFaces.designer.labels.hollow'.tr(),
            value: hand.hollow,
            onChanged: (value) =>
                onChanged('hollow', hand.copyWith(hollow: value)),
          ),
          FaceSwitchControl(
            identifier: 'face_hand_path',
            label: 'features.watchFaces.designer.labels.path'.tr(),
            value: hand.path,
            onChanged: (value) => onChanged('path', hand.copyWith(path: value)),
          ),
          FaceColourControl(
            identifier: 'face_hand_colour',
            label: 'features.watchFaces.designer.labels.colour'.tr(),
            value: hand.colour,
            onChanged: (value) =>
                onChanged('colour', hand.copyWith(colour: value)),
          ),
        ],
      ],
    );
  }
}
