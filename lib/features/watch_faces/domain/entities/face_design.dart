import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/face_info_source.dart';
import '../enums/face_mark_style.dart';
import 'face_background.dart';
import 'face_disc.dart';
import 'face_hand.dart';
import 'face_marks.dart';
import 'face_numbers.dart';
import 'face_ring.dart';
import 'face_text.dart';
import 'face_time.dart';

part 'face_design.freezed.dart';

@freezed
abstract class FaceDesign with _$FaceDesign {
  const factory FaceDesign({
    @Default('My design') String name,
    @Default(FaceBackground()) FaceBackground background,
    @Default(FaceDisc()) FaceDisc disc,
    @Default(
      FaceMarks(style: FaceMarkStyle.lines, count: 12, width: 2, length: 10),
    )
    FaceMarks hourMarks,
    @Default(
      FaceMarks(style: FaceMarkStyle.none, count: 60, width: 1, length: 4),
    )
    FaceMarks minuteMarks,
    @Default(FaceNumbers()) FaceNumbers numbers,
    @Default(FaceTime()) FaceTime time,
    @Default(FaceText(source: FaceInfoSource.date, y: -48)) FaceText top,
    @Default(FaceText(source: FaceInfoSource.steps, y: 46)) FaceText bottom,
    @Default(FaceText(x: -48)) FaceText left,
    @Default(FaceText(x: 48)) FaceText right,
    @Default(FaceHand(length: 44, width: 7)) FaceHand hourHand,
    @Default(FaceHand(length: 66, width: 5)) FaceHand minHand,
    @Default(FaceHand(length: 76, width: 2, tail: 18, colour: 'accent'))
    FaceHand secHand,
    @Default(5) double capSize,
    @Default('accent') String capColour,
    @Default(FaceRing(radius: 84)) FaceRing ring1,
    @Default(FaceRing(radius: 72)) FaceRing ring2,
  }) = _FaceDesign;

  static const int maxNameLength = 24;
  static const int maxTextLength = 16;
}
