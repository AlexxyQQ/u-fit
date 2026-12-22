import 'dart:typed_data';

abstract final class MoYoungRgb565 {
  static const int reserved = 0x0821;

  static int pixel({required int red, required int green, required int blue}) {
    final value = ((red >> 3) << 11) | ((green >> 2) << 5) | (blue >> 3);
    return value == reserved ? value + 1 : value;
  }

  static Uint8List fromRgba({required Uint8List rgba}) {
    final result = Uint8List(rgba.length ~/ 4 * 2);
    for (var i = 0, out = 0; i + 3 < rgba.length; i += 4, out += 2) {
      final value = pixel(red: rgba[i], green: rgba[i + 1], blue: rgba[i + 2]);
      result[out] = value >> 8;
      result[out + 1] = value & 0xff;
    }
    return result;
  }
}
