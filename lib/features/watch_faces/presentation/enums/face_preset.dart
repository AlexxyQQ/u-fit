import 'package:easy_localization/easy_localization.dart';

import '../../domain/entities/face_background.dart';
import '../../domain/entities/face_design.dart';
import '../../domain/entities/face_disc.dart';
import '../../domain/entities/face_hand.dart';
import '../../domain/entities/face_marks.dart';
import '../../domain/entities/face_ring.dart';
import '../../domain/entities/face_text.dart';
import '../../domain/entities/face_time.dart';
import '../../domain/enums/face_box.dart';
import '../../domain/enums/face_fill.dart';
import '../../domain/enums/face_hand_shape.dart';
import '../../domain/enums/face_mark_style.dart';
import '../../domain/enums/face_ring_source.dart';

enum FacePreset {
  blank,
  pill,
  radar,
  horizon,
  segment;

  static const FaceMarks _noMarks = FaceMarks(
    style: FaceMarkStyle.none,
    count: 12,
    width: 2,
    length: 10,
  );

  // The ready-made faces start without hands or info text, as in the mockup.
  static const FaceHand _noHand = FaceHand(
    shape: FaceHandShape.none,
    length: 44,
    width: 7,
  );
  static const FaceText _noText = FaceText();

  String get label => 'features.watchFaces.designer.presets.$name'.tr();

  FaceDesign get design => switch (this) {
    blank => const FaceDesign(),
    pill => const FaceDesign(
      background: FaceBackground(colour: '#08090c'),
      hourHand: _noHand,
      minHand: _noHand,
      secHand: _noHand,
      capSize: 0,
      top: _noText,
      bottom: _noText,
      hourMarks: _noMarks,
      time: FaceTime(
        y: -36,
        size: 22,
        box: FaceBox.pill,
        pad: 10,
        boxColour: '#161820',
        line: 1,
        lineColour: '#282c3a',
      ),
    ),
    radar => const FaceDesign(
      background: FaceBackground(colour: '#050608'),
      hourHand: _noHand,
      minHand: _noHand,
      secHand: FaceHand(shape: FaceHandShape.lollipop, length: 84, width: 9),
      capSize: 0,
      top: _noText,
      bottom: _noText,
      hourMarks: _noMarks,
      time: FaceTime(size: 20),
      ring1: FaceRing(
        radius: 82,
        source: FaceRingSource.plain,
        width: 1.5,
        colour: '#1d242b',
        track: false,
      ),
      ring2: FaceRing(
        radius: 54,
        source: FaceRingSource.plain,
        width: 1.5,
        colour: '#1d242b',
        track: false,
      ),
    ),
    horizon => const FaceDesign(
      background: FaceBackground(
        fill: FaceFill.gradient,
        colour: 'accent',
        endColour: '#050507',
      ),
      hourHand: _noHand,
      minHand: _noHand,
      secHand: _noHand,
      capSize: 0,
      top: _noText,
      bottom: _noText,
      disc: FaceDisc(size: 22, y: -6, colour: 'accent'),
      hourMarks: _noMarks,
      time: FaceTime(size: 25, y: 43),
    ),
    segment => const FaceDesign(
      background: FaceBackground(colour: '#08080a'),
      hourHand: _noHand,
      minHand: _noHand,
      secHand: _noHand,
      capSize: 0,
      top: _noText,
      bottom: _noText,
      hourMarks: _noMarks,
      time: FaceTime(
        spacing: 2,
        colour: 'accent',
        box: FaceBox.pill,
        pad: 13,
        boxColour: '#121318',
        line: 1,
        lineColour: '#242630',
      ),
    ),
  };
}
