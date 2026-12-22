import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/face_mark_style.dart';

part 'face_marks.freezed.dart';

@freezed
abstract class FaceMarks with _$FaceMarks {
  const factory FaceMarks({
    required FaceMarkStyle style,
    required int count,
    required double width,
    required double length,
    @Default(true) bool round,
    @Default(5) double inset,
    @Default(false) bool bold,
    @Default(1) int rings,
    @Default(10) double gap,
    @Default(100) double opacity,
    @Default('auto') String colour,
  }) = _FaceMarks;
}
