import 'package:freezed_annotation/freezed_annotation.dart';

part 'face_disc.freezed.dart';

@freezed
abstract class FaceDisc with _$FaceDisc {
  const factory FaceDisc({
    @Default(0) double size,
    @Default(0) double y,
    @Default('#24262c') String colour,
    @Default(0) double line,
    @Default('auto') String lineColour,
  }) = _FaceDisc;
}
