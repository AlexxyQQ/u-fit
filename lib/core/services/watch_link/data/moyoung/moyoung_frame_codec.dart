import 'dart:math';
import 'dart:typed_data';

import '../../../../error/app_exception.dart';

abstract final class MoYoungFrameCodec {
  static const int headerLength = 5;
  static const int shortChunk = 20;
  static const int maxLength = 511;

  static int chunkSize({required int mtu}) {
    final usable = min(mtu, 250) - 3;
    final aligned = usable - usable % 4;
    return aligned < shortChunk ? shortChunk : aligned;
  }

  static Uint8List encode({
    required int command,
    required int chunk,
    List<int> payload = const [],
  }) {
    final length = headerLength + payload.length;
    final isShort = chunk == shortChunk;
    if (length > (isShort ? 0xff : maxLength)) {
      throw ValidationException(debugMessage: 'Frame of $length bytes');
    }
    return Uint8List.fromList([
      0xfe,
      0xea,
      if (isShort) 0x10 else 0x20 | (length >> 8),
      length & 0xff,
      command,
      ...payload,
    ]);
  }

  static List<Uint8List> split({
    required Uint8List bytes,
    required int chunk,
  }) => [
    for (var start = 0; start < bytes.length; start += chunk)
      Uint8List.sublistView(bytes, start, min(start + chunk, bytes.length)),
  ];

  static int declaredLength({required List<int> bytes}) {
    if (bytes.length < 4 || bytes[0] != 0xfe || bytes[1] != 0xea) {
      return 0;
    }
    final length = bytes[2] == 0x10
        ? bytes[3]
        : ((bytes[2] & 1) << 8) | bytes[3];
    return length < headerLength ? 0 : length;
  }

  static String hex({required List<int> bytes}) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');

  static List<int>? parseHex({required String text}) {
    final digits = text.replaceAll(
      RegExp(r'[\s:,-]|0x', caseSensitive: false),
      '',
    );
    if (digits.isEmpty ||
        digits.length.isOdd ||
        !RegExp(r'^[0-9a-fA-F]+$').hasMatch(digits)) {
      return null;
    }
    return [
      for (var i = 0; i < digits.length; i += 2)
        int.parse(digits.substring(i, i + 2), radix: 16),
    ];
  }
}
