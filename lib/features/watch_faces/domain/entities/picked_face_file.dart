import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'picked_face_file.freezed.dart';

@freezed
abstract class PickedFaceFile with _$PickedFaceFile {
  const factory PickedFaceFile({
    required String name,
    required Uint8List bytes,
  }) = _PickedFaceFile;
}
