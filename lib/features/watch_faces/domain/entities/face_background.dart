import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/face_fill.dart';
import '../enums/face_gradient_shape.dart';

part 'face_background.freezed.dart';

@freezed
abstract class FaceBackground with _$FaceBackground {
  const factory FaceBackground({
    @Default(FaceFill.solid) FaceFill fill,
    @Default('#1a1c20') String colour,
    @Default('#08080a') String endColour,
    @Default(FaceGradientShape.linear) FaceGradientShape shape,
    @Default(0) double angle,
    @Default(0) double start,
    @Default(100) double zoom,
    @Default(0) double x,
    @Default(0) double y,
    @Default(20) double dim,
    Uint8List? photo,
  }) = _FaceBackground;
}
