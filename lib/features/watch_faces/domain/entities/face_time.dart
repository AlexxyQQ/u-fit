import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/face_box.dart';
import '../enums/face_font.dart';
import '../enums/face_time_layout.dart';
import '../enums/face_weight.dart';

part 'face_time.freezed.dart';

@freezed
abstract class FaceTime with _$FaceTime {
  const factory FaceTime({
    @Default(FaceTimeLayout.digits) FaceTimeLayout layout,
    @Default(34) double size,
    @Default(0) double x,
    @Default(0) double y,
    @Default('auto') String colour,
    @Default(FaceFont.mono) FaceFont font,
    @Default(FaceWeight.bold) FaceWeight weight,
    @Default(0) double spacing,
    @Default(FaceBox.none) FaceBox box,
    @Default(8) double pad,
    @Default('#24262c') String boxColour,
    @Default(0) double line,
    @Default('accent') String lineColour,
  }) = _FaceTime;
}
