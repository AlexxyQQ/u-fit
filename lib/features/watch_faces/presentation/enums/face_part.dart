import 'package:easy_localization/easy_localization.dart';

import '../../domain/entities/face_background.dart';
import '../../domain/entities/face_design.dart';
import '../../domain/entities/face_disc.dart';
import '../../domain/entities/face_numbers.dart';
import '../../domain/entities/face_time.dart';

enum FacePart {
  start,
  background,
  hourHand,
  minuteHand,
  secondHand,
  centre,
  hourMarks,
  minuteMarks,
  numbers,
  time,
  top,
  bottom,
  left,
  right,
  ring1,
  ring2;

  String get label => 'features.watchFaces.designer.parts.$name'.tr();

  FaceDesign reset({required FaceDesign design}) {
    const initial = FaceDesign();
    return switch (this) {
      start => design.copyWith(name: initial.name),
      background => design.copyWith(background: const FaceBackground()),
      hourHand => design.copyWith(hourHand: initial.hourHand),
      minuteHand => design.copyWith(minHand: initial.minHand),
      secondHand => design.copyWith(secHand: initial.secHand),
      centre => design.copyWith(
        disc: const FaceDisc(),
        capSize: initial.capSize,
        capColour: initial.capColour,
      ),
      hourMarks => design.copyWith(hourMarks: initial.hourMarks),
      minuteMarks => design.copyWith(minuteMarks: initial.minuteMarks),
      numbers => design.copyWith(numbers: const FaceNumbers()),
      time => design.copyWith(time: const FaceTime()),
      top => design.copyWith(top: initial.top),
      bottom => design.copyWith(bottom: initial.bottom),
      left => design.copyWith(left: initial.left),
      right => design.copyWith(right: initial.right),
      ring1 => design.copyWith(ring1: initial.ring1),
      ring2 => design.copyWith(ring2: initial.ring2),
    };
  }
}
