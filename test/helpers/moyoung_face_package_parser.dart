import 'dart:math';
import 'dart:typed_data';

typedef FaceImageRef = ({int offset, int width, int height});

typedef FaceRecord = ({
  int at,
  int type,
  Uint8List bytes,
  int? selector,
  int? option,
  int? count,
  List<int> fontIds,
  List<Point<int>> points,
  List<FaceImageRef> images,
});

class MoYoungFacePackage {
  MoYoungFacePackage._({
    required this.data,
    required this.thumbnail,
    required this.fonts,
    required this.pixel,
    required this.pixelIsRelative,
    required this.background,
    required this.records,
    required this.layoutOffset,
    required this.recordsEnd,
    required this.metadataEnd,
  });

  static const List<int> pixelSignature = [4, 0, 0x80, 0, 1, 0, 0, 0];
  static const int fontGroupLength = 83;

  final Uint8List data;
  final FaceImageRef thumbnail;
  final List<List<FaceImageRef>> fonts;
  final FaceImageRef pixel;
  final bool pixelIsRelative;
  final FaceImageRef background;
  final List<FaceRecord> records;
  final int layoutOffset;
  final int recordsEnd;
  final int metadataEnd;

  bool get hasLeadingPixel =>
      !allImages.any((i) => i.offset == metadataEnd) &&
      _matches(data, metadataEnd, pixelSignature);

  List<FaceRecord> recordsOf(int type) =>
      records.where((r) => r.type == type).toList();

  List<FaceImageRef> get allImages => [
    thumbnail,
    pixel,
    background,
    for (final font in fonts) ...font,
    for (final record in records) ...record.images,
  ];

  static MoYoungFacePackage parse(Uint8List data) {
    final view = ByteData.sublistView(data);
    int u16(int at) => view.getUint16(at, Endian.little);
    int u32(int at) => view.getUint32(at, Endian.little);
    FaceImageRef ref(int at) =>
        (offset: u32(at), width: u16(at + 4), height: u16(at + 6));
    _expect(
      data[0] == 0x23 && data[1] == 0 && data[2] == 0xff && data[3] == 0xff,
      'magic',
    );
    final thumbnail = ref(4);
    _expect(u16(12) == 16, 'font table offset');
    final layoutOffset = u16(14);
    final fonts = <List<FaceImageRef>>[];
    var pos = 16;
    while (data[pos] == 1 && data[pos + 1] == 1) {
      _expect(data[pos + 2] == fonts.length, 'sequential font id');
      fonts.add([for (var d = 0; d < 10; d++) ref(pos + 3 + d * 8)]);
      pos += fontGroupLength;
    }
    _expect(
      data[pos] == 0 && data[pos + 1] == 0 && pos + 2 == layoutOffset,
      'font terminator',
    );
    _expect(data[layoutOffset] == 1 && data[layoutOffset + 1] == 0x23, 'pixel');
    final pixelStored = ref(layoutOffset + 2);
    _expect(data[layoutOffset + 10] == 1, 'layout constant');
    final background = ref(layoutOffset + 16);
    pos = layoutOffset + 24;
    final records = <FaceRecord>[];
    while (data[pos] == 1) {
      final record = _record(data: data, at: pos, ref: ref, u16: u16);
      records.add(record);
      pos += record.bytes.length;
    }
    final recordsEnd = pos;
    final metadataEnd = (recordsEnd + 2 + 3) & ~3;
    final absolute =
        pixelStored.offset >= metadataEnd &&
        _matches(data, pixelStored.offset, pixelSignature);
    final relative = _matches(
      data,
      pixelStored.offset + metadataEnd,
      pixelSignature,
    );
    _expect(absolute != relative, 'pixel pointer base');
    final pixel = absolute
        ? pixelStored
        : (
            offset: pixelStored.offset + metadataEnd,
            width: pixelStored.width,
            height: pixelStored.height,
          );
    _expect(
      data.sublist(recordsEnd, metadataEnd).every((b) => b == 0),
      'zero suffix',
    );
    return MoYoungFacePackage._(
      data: data,
      thumbnail: thumbnail,
      fonts: fonts,
      pixel: pixel,
      pixelIsRelative: !absolute,
      background: background,
      records: records,
      layoutOffset: layoutOffset,
      recordsEnd: recordsEnd,
      metadataEnd: metadataEnd,
    );
  }

  ({Uint8List rgba, int end}) decode(FaceImageRef image) {
    final rowTable = ByteData.sublistView(
      data,
      image.offset,
      image.offset + 4 * image.height,
    );
    final rgba = Uint8List(image.width * image.height * 4);
    var rowStart = 4 * image.height;
    var out = 0;
    for (var y = 0; y < image.height; y++) {
      final word = rowTable.getUint32(y * 4, Endian.little);
      final start = word & 0x1fffff;
      final size = word >> 21;
      _expect(start == rowStart && size > 0, 'row interval');
      var at = image.offset + start;
      final end = at + size;
      var pixels = 0;
      while (at < end) {
        final control = data[at++];
        final length = control & 0x7f;
        final repeated = control & 0x80 != 0;
        _expect(length > 0 && pixels + length <= image.width, 'packet length');
        for (var i = 0; i < (repeated ? 1 : length); i++) {
          final alpha = data[at];
          final value = data[at + 1] << 8 | data[at + 2];
          at += 3;
          for (var r = 0; r < (repeated ? length : 1); r++) {
            rgba[out++] = (value >> 11) * 255 ~/ 31;
            rgba[out++] = ((value >> 5) & 63) * 255 ~/ 63;
            rgba[out++] = (value & 31) * 255 ~/ 31;
            rgba[out++] = alpha;
          }
        }
        pixels += length;
      }
      _expect(at == end && pixels == image.width, 'row width');
      rowStart += size;
    }
    return (rgba: rgba, end: image.offset + rowStart);
  }

  static FaceRecord _record({
    required Uint8List data,
    required int at,
    required FaceImageRef Function(int) ref,
    required int Function(int) u16,
  }) {
    final type = data[at + 1];
    Point<int> point(int o) => Point(u16(at + o), u16(at + o + 2));
    List<FaceImageRef> images(int o, int n) => [
      for (var i = 0; i < n; i++) ref(at + o + i * 8),
    ];
    FaceRecord make(
      int length, {
      int? selector,
      int? option,
      int? count,
      List<int> fontIds = const [],
      List<Point<int>> points = const [],
      List<FaceImageRef> images = const [],
    }) => (
      at: at,
      type: type,
      bytes: Uint8List.sublistView(data, at, at + length),
      selector: selector,
      option: option,
      count: count,
      fontIds: fontIds,
      points: points,
      images: images,
    );
    FaceRecord numeric(int length, {List<FaceImageRef> extra = const []}) =>
        make(
          length,
          fontIds: [data[at + 2]],
          option: data[at + 3],
          points: [point(4)],
          images: extra,
        );
    return switch (type) {
      0x00 => make(14, points: [point(2)], images: images(6, 1)),
      0x02 => make(
        34,
        fontIds: data.sublist(at + 2, at + 6),
        points: [for (var i = 0; i < 4; i++) point(6 + i * 4)],
      ),
      0x04 => make(
        63,
        option: data[at + 2],
        points: [point(3)],
        images: images(7, 7),
      ),
      0x06 || 0x07 => numeric(26),
      0x08 => numeric(42, extra: images(32, 1)),
      0x09 => numeric(17),
      0x0a => make(
        19,
        selector: data[at + 2],
        points: [point(3), point(15)],
        images: images(7, 1),
      ),
      0x0d || 0x0f || 0x18 => make(
        12,
        fontIds: [data[at + 2], data[at + 3]],
        points: [point(4), point(8)],
      ),
      0x0e => make(198, points: [point(2)], images: images(6, 12)),
      0x11 => make(
        27,
        option: data[at + 2],
        points: [point(3), point(7)],
        images: images(11, 2),
      ),
      0x12 => make(
        8 + 8 * data[at + 3],
        selector: data[at + 2],
        count: data[at + 3],
        points: [point(4)],
        images: images(8, data[at + 3]),
      ),
      0x15 => make(
        8,
        fontIds: [data[at + 2]],
        option: data[at + 3],
        points: [point(4)],
      ),
      0x1b => make(
        7 + 8 * data[at + 2],
        count: data[at + 2],
        points: [point(3)],
        images: images(7, data[at + 2]),
      ),
      0x1c => make(
        32,
        fontIds: [data[at + 2]],
        option: data[at + 3],
        points: [point(4)],
        images: images(8, 3),
      ),
      0x23 => make(10, images: images(2, 1)),
      _ => throw FormatException('Unknown record type $type at $at'),
    };
  }

  static bool _matches(Uint8List data, int at, List<int> bytes) {
    for (var i = 0; i < bytes.length; i++) {
      if (data[at + i] != bytes[i]) {
        return false;
      }
    }
    return true;
  }

  static void _expect(bool ok, String what) {
    if (!ok) {
      throw FormatException('Invalid package: $what');
    }
  }
}
