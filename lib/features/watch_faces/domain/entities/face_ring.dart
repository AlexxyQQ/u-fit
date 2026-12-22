import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/face_ring_look.dart';
import '../enums/face_ring_source.dart';

part 'face_ring.freezed.dart';

@freezed
abstract class FaceRing with _$FaceRing {
  const factory FaceRing({
    required double radius,
    @Default(FaceRingSource.none) FaceRingSource source,
    @Default(FaceRingLook.round) FaceRingLook look,
    @Default(6) double width,
    @Default(0) double start,
    @Default('accent') String colour,
    @Default(true) bool track,
    @Default('auto') String trackColour,
  }) = _FaceRing;
}
