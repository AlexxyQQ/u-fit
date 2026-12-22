import 'dart:typed_data';

class FaceSprite {
  const FaceSprite({
    required this.rgba,
    required this.width,
    required this.height,
  });

  final Uint8List rgba;
  final int width;
  final int height;
}
