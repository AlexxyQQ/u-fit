import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'prepared_photo.freezed.dart';

@freezed
abstract class PreparedPhoto with _$PreparedPhoto {
  const factory PreparedPhoto({
    required Uint8List imageRgba,
    required Uint8List thumbRgba,
  }) = _PreparedPhoto;
}
