import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_dial_compiler.dart';

void main() {
  test('writes descriptors and decodable ARGB8565 rows', () {
    final background = Uint8List(466 * 466 * 4);
    final thumbnail = Uint8List(280 * 280 * 4);
    // Mix literals, a run crossing 127 pixels, alpha and RGB quantization.
    final digit = Uint8List(130 * 4);
    for (var x = 0; x < 130; x++) {
      digit.setRange(
        x * 4,
        x * 4 + 4,
        x == 0 ? [255, 129, 7, 42] : [32, 64, 96, 200],
      );
    }
    final bytes = MoyoungDialCompiler.compile(
      backgroundRgba: background,
      digitRgba: List.generate(10, (_) => digit),
      digitWidth: 130,
      digitHeight: 1,
      positions: const [
        Point(0, 0),
        Point(100, 2),
        Point(200, 4),
        Point(300, 6),
      ],
      thumbnailRgba: thumbnail,
    );
    final data = ByteData.sublistView(bytes);
    int u16(int offset) => data.getUint16(offset, Endian.little);
    int u32(int offset) => data.getUint32(offset, Endian.little);
    expect(bytes.sublist(0, 4), [0x23, 0, 255, 255]);
    expect(u16(14), 101);
    expect(u32(117), 164);
    expect([u16(121), u16(123)], [466, 466]);
    expect([u16(131), u16(133), u16(143), u16(145)], [0, 0, 300, 6]);
    final digitOffset = u32(19);
    expect([u16(23), u16(25)], [130, 1]);
    final row = u32(digitOffset);
    expect(row & 0x1fffff, 4);
    expect(row >> 21, 12);
    expect(bytes.sublist(digitOffset + 4, digitOffset + 16), [
      1, 42, 0xfc, 0, // literal
      0xff, 200, 0x22, 0x0c, // 127 repeated pixels
      0x82, 200, 0x22, 0x0c,
    ]);
    expect(u32(103) + 164, lessThan(u32(4)));
    expect([u16(8), u16(10)], [280, 280]);
    expect(bytes.length % 4, 0);
  });

  test('rejects invalid inputs before producing a package', () {
    expect(
      () => MoyoungDialCompiler.compile(
        backgroundRgba: Uint8List(1),
        digitRgba: [],
        digitWidth: 1,
        digitHeight: 1,
        positions: [],
        thumbnailRgba: Uint8List(280 * 280 * 4),
      ),
      throwsArgumentError,
    );
  });
}
