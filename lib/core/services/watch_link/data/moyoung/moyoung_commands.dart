abstract final class MoYoungCommands {
  static const int userInfo = 0x12;
  static const int selectFace = 0x19;
  static const int otherMessages = 0x1c;
  static const int currentFace = 0x29;
  static const int time = 0x31;
  static const int setPhotoLayout = 0x38;
  static const int photoLayout = 0x39;
  static const int message = 0x41;
  static const int version = 0x5a;
  static const int callerName = 0x65;
  static const int weatherRequest = 0x64;
  static const int camera = 0x66;
  static const int phoneControl = 0x67;
  static const int photoTransfer = 0x6e;
  static const int faceTransfer = 0x74;
  static const int bind = 0x77;
  static const int bindResult = 0x87;
  static const int watchFace = 0xb4;
  static const int fileSupport = 0xb7;
  static const int capabilities = 0xb9;
  static const int deviceInfo = 0xba;
  static const int extended = 0xbb;

  static const int stopRinging = 0xff;
  static const int rejectCall = 0x03;
  static const int bindSubCommand = 0x04;

  static const Set<int> understood = {
    selectFace,
    otherMessages,
    0x2c,
    0x32,
    0x33,
    0x35,
    0xb6,
    weatherRequest,
    camera,
    currentFace,
    photoLayout,
    version,
    callerName,
    phoneControl,
    photoTransfer,
    faceTransfer,
    bind,
    bindResult,
    watchFace,
    capabilities,
    deviceInfo,
    extended,
  };

  static List<int> timePayload({required DateTime localTime}) {
    final wallClock = DateTime.utc(
      localTime.year,
      localTime.month,
      localTime.day,
      localTime.hour,
      localTime.minute,
      localTime.second,
    );
    final seconds = wallClock.millisecondsSinceEpoch ~/ 1000 - 8 * 3600;
    return [...u32be(value: seconds), 8];
  }

  static List<int> timeZonePayload({required Duration offset}) => [
    0x07,
    0x00,
    ...u32le(value: offset.inSeconds),
  ];

  static List<int> bindPayload({
    required List<int> id,
    required bool hasCode,
    required int code,
  }) => [bindSubCommand, ...id, if (hasCode) 1 else 0, ...u32le(value: code)];

  static List<int> u32be({required int value}) => [
    (value >> 24) & 0xff,
    (value >> 16) & 0xff,
    (value >> 8) & 0xff,
    value & 0xff,
  ];

  static List<int> u32le({required int value}) =>
      u32be(value: value).reversed.toList();

  static int readU16be({required List<int> bytes, required int offset}) =>
      (bytes[offset] << 8) | bytes[offset + 1];

  static int readU16le({required List<int> bytes, required int offset}) =>
      bytes[offset] | (bytes[offset + 1] << 8);

  static int readU32le({required List<int> bytes, required int offset}) =>
      readU16le(bytes: bytes, offset: offset) |
      (readU16le(bytes: bytes, offset: offset + 2) << 16);

  static int firmwareCode({required String? firmware}) {
    final parts = firmware?.split('-') ?? const <String>[];
    final digits = parts.length < 3
        ? null
        : int.tryParse(parts[2].replaceAll(RegExp(r'\D'), ''));
    return digits ?? 200;
  }

  static Duration pauseAfter({required int command}) => switch (command) {
    0x04 || phoneControl => const Duration(milliseconds: 50),
    0x11 ||
    userInfo ||
    0x3b ||
    0x3c ||
    0x34 ||
    0x35 ||
    0x36 ||
    0x37 => const Duration(milliseconds: 300),
    0x33 => const Duration(milliseconds: 500),
    _ => const Duration(milliseconds: 150),
  };

  static bool isForbidden({required int command, required List<int> payload}) =>
      switch (command) {
        0x51 || 0x63 || 0xf8 || 0xfb => true,
        version =>
          payload.isEmpty || !const {0, 1, 2, 9}.contains(payload.first),
        _ => false,
      };
}
