import 'dart:math';

import '../enums/face_digit_alignment.dart';
import '../enums/face_live_kind.dart';
import 'face_digit_font.dart';
import 'face_sprite.dart';

class FaceLiveElement {
  const FaceLiveElement({
    required this.kind,
    required this.positions,
    this.font,
    this.sprites = const [],
    this.alignment = FaceDigitAlignment.center,
    this.accessory,
    this.pivot = const Point(233, 233),
  });

  final FaceLiveKind kind;
  final List<Point<int>> positions;
  final FaceDigitFont? font;
  final List<FaceSprite> sprites;
  final FaceDigitAlignment alignment;
  final FaceSprite? accessory;
  final Point<int> pivot;
}
