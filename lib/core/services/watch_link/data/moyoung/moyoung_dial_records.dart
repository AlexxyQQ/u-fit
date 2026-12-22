import 'dart:math';

import '../../domain/entities/face_digit_font.dart';
import '../../domain/entities/face_live_element.dart';
import '../../domain/enums/face_digit_alignment.dart';
import '../../domain/enums/face_live_kind.dart';
import 'moyoung_dial_record_writer.dart';

abstract final class MoYoungDialRecords {
  static const int maxProgressImages = 255;

  static DialRecord time({
    required int fontId,
    required List<Point<int>> positions,
  }) {
    final out = MoYoungDialRecordWriter()
      ..u8(1)
      ..u8(0x02);
    for (var i = 0; i < 4; i++) {
      out.u8(fontId);
    }
    positions.forEach(out.point);
    return out.finish(length: 34);
  }

  static List<DialRecord> element({
    required FaceLiveElement element,
    required int Function(FaceDigitFont font) fontId,
  }) {
    final kind = element.kind;
    final positions = element.positions;
    final sprites = element.sprites;
    _require(
      positions.length == _positionCount(kind),
      '${kind.name} needs ${_positionCount(kind)} position(s)',
    );
    final spriteCount = _spriteCount(kind);
    _require(
      spriteCount == null
          ? sprites.length >= 2 && sprites.length <= maxProgressImages
          : sprites.length == spriteCount,
      '${kind.name} has ${sprites.length} sprites',
    );
    final font = element.font;
    if (_usesFont(kind)) {
      _require(
        font != null && font.glyphs.length == FaceDigitFont.glyphCount,
        '${kind.name} needs a ten glyph font',
      );
    }
    final out = MoYoungDialRecordWriter()..u8(1);
    switch (kind) {
      case FaceLiveKind.heartRate:
        final dash = element.accessory;
        final placeholder = dash == null
            ? null
            : (MoYoungDialRecordWriter()
                    ..u8(1)
                    ..u8(0x23)
                    ..sprite(dash))
                  .finish(length: 10);
        _numeric(out: out, code: 0x06, element: element, fontId: fontId);
        return [?placeholder, out.finish(length: 26)];
      case FaceLiveKind.steps:
        _numeric(out: out, code: 0x07, element: element, fontId: fontId);
        return [out.finish(length: 26)];
      case FaceLiveKind.calories:
        _numeric(out: out, code: 0x09, element: element, fontId: fontId);
        return [out.finish(length: 17)];
      case FaceLiveKind.battery:
        _numeric(out: out, code: 0x15, element: element, fontId: fontId);
        return [out.finish(length: 8)];
      case FaceLiveKind.distance:
        final point = element.accessory;
        _require(point != null, 'distance needs a decimal point sprite');
        _numeric(out: out, code: 0x08, element: element, fontId: fontId);
        out
          ..padTo(length: 32)
          ..sprite(point!);
        return [out.finish(length: 42)];
      case FaceLiveKind.dayOfMonth:
      case FaceLiveKind.monthNumber:
        final id = fontId(font!);
        out
          ..u8(kind == FaceLiveKind.dayOfMonth ? 0x0d : 0x0f)
          ..u8(id)
          ..u8(id)
          ..point(positions[0])
          ..point(positions[1]);
        return [out.finish(length: 12)];
      case FaceLiveKind.weekday:
        out
          ..u8(0x04)
          ..u8(1)
          ..point(positions[0]);
        sprites.forEach(out.sprite);
        return [out.finish(length: 63)];
      case FaceLiveKind.monthName:
        out
          ..u8(0x0e)
          ..point(positions[0]);
        sprites.forEach(out.sprite);
        return [out.finish(length: 198)];
      case FaceLiveKind.meridiem:
        out
          ..u8(0x11)
          ..u8(0)
          ..point(positions[0])
          ..point(positions[1]);
        sprites.forEach(out.sprite);
        return [out.finish(length: 27)];
      case FaceLiveKind.stepsProgress:
      case FaceLiveKind.caloriesProgress:
      case FaceLiveKind.batteryProgress:
        out
          ..u8(0x12)
          ..u8(switch (kind) {
            FaceLiveKind.stepsProgress => 0,
            FaceLiveKind.caloriesProgress => 2,
            _ => 6,
          })
          ..u8(sprites.length)
          ..point(positions[0]);
        sprites.forEach(out.sprite);
        return [out.finish(length: 8 + 8 * sprites.length)];
      case FaceLiveKind.hourHand:
      case FaceLiveKind.minuteHand:
      case FaceLiveKind.secondHand:
        out
          ..u8(0x0a)
          ..u8(switch (kind) {
            FaceLiveKind.hourHand => 0,
            FaceLiveKind.minuteHand => 1,
            _ => 2,
          })
          ..point(positions[0])
          ..sprite(sprites[0])
          ..point(element.pivot);
        return [out.finish(length: 19)];
      case FaceLiveKind.hub:
        out
          ..u8(0x00)
          ..point(positions[0])
          ..sprite(sprites[0]);
        return [out.finish(length: 14)];
    }
  }

  static void _numeric({
    required MoYoungDialRecordWriter out,
    required int code,
    required FaceLiveElement element,
    required int Function(FaceDigitFont font) fontId,
  }) {
    out
      ..u8(code)
      ..u8(fontId(element.font!))
      ..u8(switch (element.alignment) {
        FaceDigitAlignment.left => 0,
        FaceDigitAlignment.right => 1,
        FaceDigitAlignment.center => 2,
      })
      ..point(element.positions[0]);
  }

  static bool _usesFont(FaceLiveKind kind) => switch (kind) {
    FaceLiveKind.heartRate ||
    FaceLiveKind.steps ||
    FaceLiveKind.distance ||
    FaceLiveKind.calories ||
    FaceLiveKind.battery ||
    FaceLiveKind.dayOfMonth ||
    FaceLiveKind.monthNumber => true,
    _ => false,
  };

  static int _positionCount(FaceLiveKind kind) => switch (kind) {
    FaceLiveKind.dayOfMonth ||
    FaceLiveKind.monthNumber ||
    FaceLiveKind.meridiem => 2,
    _ => 1,
  };

  static int? _spriteCount(FaceLiveKind kind) => switch (kind) {
    FaceLiveKind.weekday => 7,
    FaceLiveKind.monthName => 12,
    FaceLiveKind.meridiem => 2,
    FaceLiveKind.hourHand ||
    FaceLiveKind.minuteHand ||
    FaceLiveKind.secondHand ||
    FaceLiveKind.hub => 1,
    FaceLiveKind.stepsProgress ||
    FaceLiveKind.caloriesProgress ||
    FaceLiveKind.batteryProgress => null,
    _ => 0,
  };

  static void _require(bool condition, String message) {
    if (!condition) {
      throw ArgumentError(message);
    }
  }
}
