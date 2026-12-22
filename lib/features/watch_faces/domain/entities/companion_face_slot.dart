import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import 'face_design.dart';

part 'companion_face_slot.freezed.dart';

@freezed
abstract class CompanionFaceSlot with _$CompanionFaceSlot {
  const factory CompanionFaceSlot({
    required int slot,
    required String name,
    required Uint8List bytes,
    required int faceId,
    FaceDesign? design,
  }) = _CompanionFaceSlot;
}
