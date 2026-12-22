import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_frame_codec.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_frame_decoder.dart';

void main() {
  test('encodes the captured initial version query', () {
    expect(MoYoungFrameCodec.encode(command: 0x5a, chunk: 20, payload: [0]), [
      0xfe,
      0xea,
      0x10,
      0x06,
      0x5a,
      0x00,
    ]);
  });

  test('reassembles the captured bind acknowledgement', () {
    final decoder = MoYoungFrameDecoder();
    expect(decoder.feed(bytes: [0xfe, 0xea, 0x20, 0x07, 0x87]), isNull);
    final frame = decoder.feed(bytes: [0x04, 0x01]);
    expect(frame?.command, 0x87);
    expect(frame?.payload, [0x04, 0x01]);
  });
}
