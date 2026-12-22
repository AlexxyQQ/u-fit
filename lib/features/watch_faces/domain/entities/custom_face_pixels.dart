import 'dart:math';
import 'dart:typed_data';

import '../../../../core/services/watch_link/domain/entities/face_live_element.dart';

class CustomFacePixels {
  const CustomFacePixels({
    required this.background,
    required this.digits,
    required this.digitWidth,
    required this.digitHeight,
    required this.positions,
    required this.thumbnail,
    this.elements = const [],
  });
  final Uint8List background;
  final List<Uint8List> digits;
  final int digitWidth;
  final int digitHeight;
  final List<Point<int>> positions;
  final Uint8List thumbnail;
  final List<FaceLiveElement> elements;
}
