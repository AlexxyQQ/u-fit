import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/face_box.dart';
import '../enums/face_font.dart';
import '../enums/face_info_source.dart';
import '../enums/face_weight.dart';

part 'face_text.freezed.dart';

@freezed
abstract class FaceText with _$FaceText {
  const factory FaceText({
    @Default(FaceInfoSource.none) FaceInfoSource source,
    @Default('HELLO') String text,
    @Default(true) bool unit,
    @Default(12) double size,
    @Default(0) double x,
    @Default(0) double y,
    @Default('accent') String colour,
    @Default(FaceFont.mono) FaceFont font,
    @Default(FaceWeight.bold) FaceWeight weight,
    @Default(0) double spacing,
    @Default(FaceBox.none) FaceBox box,
    @Default(8) double pad,
    @Default('#24262c') String boxColour,
    @Default(0) double line,
    @Default('accent') String lineColour,
  }) = _FaceText;
}
