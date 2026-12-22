abstract final class MoYoungCrc16 {
  static int compute({required Iterable<int> bytes}) {
    var crc = 0xfeea;
    for (final byte in bytes) {
      crc ^= (byte & 0xff) << 8;
      for (var bit = 0; bit < 8; bit++) {
        crc = ((crc << 1) ^ ((crc & 0x8000) != 0 ? 0x1021 : 0)) & 0xffff;
      }
    }
    return crc;
  }
}
