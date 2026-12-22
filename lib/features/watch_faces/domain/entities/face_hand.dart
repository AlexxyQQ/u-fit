import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/face_hand_shape.dart';

part 'face_hand.freezed.dart';

@freezed
abstract class FaceHand with _$FaceHand {
  const factory FaceHand({
    required double length,
    required double width,
    @Default(FaceHandShape.baton) FaceHandShape shape,
    @Default(0) double tail,
    @Default(4) double round,
    @Default(false) bool hollow,
    @Default(false) bool path,
    @Default('auto') String colour,
  }) = _FaceHand;
}
