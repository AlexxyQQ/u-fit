import 'dart:math';
import 'dart:typed_data';

import '../../domain/entities/face_digit_font.dart';
import '../../domain/entities/face_live_element.dart';
import '../../domain/entities/face_sprite.dart';
import '../../domain/enums/face_live_kind.dart';
import 'moyoung_dial_record_writer.dart';
import 'moyoung_dial_records.dart';

/// Compiles the observed E500 digital-face package layout.
///
/// Pixels are row-major RGBA8888. The format and layout have not yet been
/// validated on firmware; this follows the research sample compiler.
class MoyoungDialCompiler {
  const MoyoungDialCompiler();

  static const int _side = 466;
  static const int _thumbnailSide = 280;
  static const int _fontGroupLength = 83;
  static const int _capacity = 1572864;

  static Uint8List compile({
    required Uint8List backgroundRgba,
    required List<Uint8List> digitRgba,
    required int digitWidth,
    required int digitHeight,
    required List<Point<int>> positions,
    required Uint8List thumbnailRgba,
    List<FaceLiveElement> elements = const [],
  }) {
    void validateImage(Uint8List pixels, int width, int height) {
      if (width <= 0 ||
          height <= 0 ||
          width > 65535 ||
          height > 65535 ||
          pixels.length != width * height * 4) {
        throw ArgumentError('Invalid RGBA image dimensions or byte length');
      }
    }

    void validateSprite(FaceSprite sprite) {
      validateImage(sprite.rgba, sprite.width, sprite.height);
      if (sprite.width > _side || sprite.height > _side) {
        throw ArgumentError('Sprite is larger than the face');
      }
    }

    validateImage(backgroundRgba, _side, _side);
    validateImage(thumbnailRgba, _thumbnailSide, _thumbnailSide);
    if (digitRgba.length != 10 || positions.length != 4) {
      throw ArgumentError('Exactly ten digits and four positions are required');
    }
    for (final digit in digitRgba) {
      validateImage(digit, digitWidth, digitHeight);
    }
    for (final position in positions) {
      if (position.x < 0 ||
          position.y < 0 ||
          position.x + digitWidth > _side ||
          position.y + digitHeight > _side) {
        throw ArgumentError('Digit position lies outside the face');
      }
    }

    final fonts = <List<FaceSprite>>[
      [
        for (final digit in digitRgba)
          FaceSprite(rgba: digit, width: digitWidth, height: digitHeight),
      ],
    ];
    int fontId(FaceDigitFont font) {
      final known = fonts.indexWhere(
        (glyphs) => [
          for (var i = 0; i < glyphs.length; i++)
            identical(glyphs[i].rgba, font.glyphs[i].rgba),
        ].every((same) => same),
      );
      if (known >= 0) {
        return known;
      }
      if (fonts.length >= 0xff) {
        throw ArgumentError('Too many digit fonts');
      }
      font.glyphs.forEach(validateSprite);
      fonts.add(font.glyphs);
      return fonts.length - 1;
    }

    final records = <DialRecord>[
      MoYoungDialRecords.time(fontId: 0, positions: positions),
      for (final element in elements) ...[
        ...MoYoungDialRecords.element(element: element, fontId: fontId),
      ],
    ];
    for (final record in records) {
      for (final (_, sprite) in record.sprites) {
        validateSprite(sprite);
      }
    }
    for (final element in elements) {
      _validatePlacement(element: element);
    }

    final fontEnd = 16 + _fontGroupLength * fonts.length;
    final layoutOffset = fontEnd + 2;
    final recordsStart = layoutOffset + 24;
    final recordsLength = records.fold<int>(0, (n, r) => n + r.bytes.length);
    final metadataEnd = (recordsStart + recordsLength + 2 + 3) & ~3;
    if (layoutOffset > 0xffff) {
      throw ArgumentError('Layout does not fit the package header');
    }
    final metadata = Uint8List(metadataEnd);
    final words = ByteData.sublistView(metadata);
    metadata.setRange(0, 4, [0x23, 0, 0xff, 0xff]);
    words
      ..setUint16(12, 16, Endian.little)
      ..setUint16(14, layoutOffset, Endian.little);
    for (var i = 0; i < fonts.length; i++) {
      metadata[16 + i * _fontGroupLength] = 1;
      metadata[17 + i * _fontGroupLength] = 1;
      metadata[18 + i * _fontGroupLength] = i;
    }
    metadata[layoutOffset] = 1;
    metadata[layoutOffset + 1] = 0x23;
    metadata[layoutOffset + 10] = 1;
    final shared = Map<Uint8List, (int, int, int)>.identity();
    final pendingSprites = <(int, FaceSprite)>[];
    var recordOffset = recordsStart;
    for (final record in records) {
      metadata.setRange(
        recordOffset,
        recordOffset + record.bytes.length,
        record.bytes,
      );
      for (final (at, sprite) in record.sprites) {
        pendingSprites.add((recordOffset + at, sprite));
      }
      recordOffset += record.bytes.length;
    }

    final images = <Uint8List>[];
    var offset = metadataEnd;
    void addImage(
      int descriptor,
      Uint8List pixels,
      int width,
      int height, {
      bool relative = false,
    }) {
      final known = shared[pixels];
      var pointer = known != null && known.$2 == width && known.$3 == height
          ? known.$1
          : null;
      if (pointer == null) {
        final encoded = _encode(pixels, width, height);
        pointer = offset;
        shared[pixels] = (offset, width, height);
        images.add(encoded);
        offset += encoded.length;
        if (offset > _capacity) {
          throw ArgumentError('Package exceeds E500 capacity');
        }
      }
      words
        ..setUint32(
          descriptor,
          relative ? pointer - metadataEnd : pointer,
          Endian.little,
        )
        ..setUint16(descriptor + 4, width, Endian.little)
        ..setUint16(descriptor + 6, height, Endian.little);
    }

    addImage(layoutOffset + 16, backgroundRgba, _side, _side);
    for (var id = 0; id < fonts.length; id++) {
      for (var i = 0; i < fonts[id].length; i++) {
        final glyph = fonts[id][i];
        addImage(
          19 + id * _fontGroupLength + i * 8,
          glyph.rgba,
          glyph.width,
          glyph.height,
        );
      }
    }
    for (final (at, sprite) in pendingSprites) {
      addImage(at, sprite.rgba, sprite.width, sprite.height);
    }
    addImage(layoutOffset + 2, Uint8List(4), 1, 1, relative: true);
    addImage(4, thumbnailRgba, _thumbnailSide, _thumbnailSide);
    final output = BytesBuilder(copy: false)..add(metadata);
    for (final image in images) {
      output.add(image);
    }
    return output.takeBytes();
  }

  static void _validatePlacement({required FaceLiveElement element}) {
    for (final (i, at) in element.positions.indexed) {
      final sprites = element.kind == FaceLiveKind.meridiem
          ? [element.sprites[i]]
          : element.sprites;
      final fits =
          at.x >= 0 &&
          at.y >= 0 &&
          at.x < _side &&
          at.y < _side &&
          sprites.every(
            (s) => at.x + s.width <= _side && at.y + s.height <= _side,
          );
      if (!fits) {
        throw ArgumentError('${element.kind.name} lies outside the face');
      }
    }
  }

  static Uint8List _encode(Uint8List rgba, int width, int height) {
    final table = ByteData(height * 4);
    final body = BytesBuilder(copy: false);
    var bodyLength = 0;
    for (var y = 0; y < height; y++) {
      final pixels = List<int>.generate(width, (x) {
        final index = (y * width + x) * 4;
        final rgb =
            ((rgba[index] >> 3) << 11) |
            ((rgba[index + 1] >> 2) << 5) |
            (rgba[index + 2] >> 3);
        return (rgba[index + 3] << 16) | rgb;
      });
      final row = <int>[];
      final literals = <int>[];
      void writePixel(int pixel) {
        row.addAll([pixel >> 16, (pixel >> 8) & 255, pixel & 255]);
      }

      void flush() {
        for (var start = 0; start < literals.length; start += 127) {
          final count = min(127, literals.length - start);
          row.add(count);
          for (var i = start; i < start + count; i++) {
            writePixel(literals[i]);
          }
        }
        literals.clear();
      }

      var x = 0;
      while (x < width) {
        var end = x + 1;
        while (end < width && pixels[end] == pixels[x]) {
          end++;
        }
        var count = end - x;
        if (count == 1) {
          literals.add(pixels[x]);
        } else {
          flush();
          while (count > 0) {
            final packet = min(count, 127);
            row.add(0x80 | packet);
            writePixel(pixels[x]);
            count -= packet;
          }
        }
        x = end;
      }
      flush();
      final rowOffset = height * 4 + bodyLength;
      if (row.length > 0x7ff || rowOffset > 0x1fffff) {
        throw ArgumentError('Image exceeds row encoding limits');
      }
      table.setUint32(y * 4, (row.length << 21) | rowOffset, Endian.little);
      body.add(row);
      bodyLength += row.length;
    }
    final output = BytesBuilder(copy: false)
      ..add(table.buffer.asUint8List())
      ..add(body.takeBytes());
    final padding = (4 - (height * 4 + bodyLength) % 4) % 4;
    output.add(List<int>.filled(padding, 255));
    return output.takeBytes();
  }
}
