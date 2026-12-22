import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/face_font.dart';
import '../enums/face_number_script.dart';
import '../enums/face_number_set.dart';
import '../enums/face_weight.dart';

part 'face_numbers.freezed.dart';

@freezed
abstract class FaceNumbers with _$FaceNumbers {
  const factory FaceNumbers({
    @Default(FaceNumberSet.none) FaceNumberSet show,
    @Default(FaceNumberScript.twelve) FaceNumberScript script,
    @Default(14) double size,
    @Default(24) double inset,
    @Default(false) bool turn,
    @Default('auto') String colour,
    @Default(FaceFont.display) FaceFont font,
    @Default(FaceWeight.bold) FaceWeight weight,
  }) = _FaceNumbers;
}
