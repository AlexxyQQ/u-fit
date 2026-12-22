import 'dart:math';

import '../../domain/entities/face_sprite.dart';

typedef DialRecord = ({List<int> bytes, List<(int, FaceSprite)> sprites});

class MoYoungDialRecordWriter {
  final List<int> _bytes = [];
  final List<(int, FaceSprite)> _sprites = [];

  void u8(int value) => _bytes.add(value);

  void point(Point<int> value) {
    _bytes.addAll([
      value.x & 0xff,
      (value.x >> 8) & 0xff,
      value.y & 0xff,
      (value.y >> 8) & 0xff,
    ]);
  }

  void sprite(FaceSprite value) {
    _sprites.add((_bytes.length, value));
    _bytes.addAll(List.filled(8, 0));
  }

  void padTo({required int length}) =>
      _bytes.addAll(List.filled(length - _bytes.length, 0));

  DialRecord finish({required int length}) {
    if (_bytes.length > length) {
      throw StateError('Record overflows its fixed length');
    }
    padTo(length: length);
    return (bytes: _bytes, sprites: _sprites);
  }
}
