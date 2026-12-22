import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_dial_compiler.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/face_digit_font.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/face_live_element.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/face_sprite.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/face_digit_alignment.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/face_live_kind.dart';

import '../../../../helpers/moyoung_face_package_parser.dart';

Uint8List pattern(int pixels, int seed) {
  final out = Uint8List(pixels * 4);
  for (var p = 0; p < pixels; p++) {
    final run = (p ~/ 7 + seed) % 5 == 0;
    final v = run ? seed * 40 : (p * 31 + seed * 17) & 255;
    out[p * 4] = v;
    out[p * 4 + 1] = (v * 3 + seed) & 255;
    out[p * 4 + 2] = (p >> 3) & 255;
    out[p * 4 + 3] = (p % 11 == 0) ? 0 : 255;
  }
  return out;
}

FaceSprite sprite(int width, int height, int seed) => FaceSprite(
  rgba: pattern(width * height, seed),
  width: width,
  height: height,
);

FaceDigitFont font(int seed) => FaceDigitFont(
  glyphs: [for (var i = 0; i < 10; i++) sprite(12, 20, seed + i)],
);

Uint8List compile({
  List<FaceLiveElement> elements = const [],
  Uint8List? background,
  List<Uint8List>? digits,
}) => MoyoungDialCompiler.compile(
  backgroundRgba: background ?? pattern(466 * 466, 1),
  digitRgba: digits ?? [for (var i = 0; i < 10; i++) pattern(20 * 30, 2 + i)],
  digitWidth: 20,
  digitHeight: 30,
  positions: const [
    Point(10, 20),
    Point(40, 20),
    Point(100, 200),
    Point(150, 200),
  ],
  thumbnailRgba: pattern(280 * 280, 3),
  elements: elements,
);

void expectDecodesTo(
  MoYoungFacePackage package,
  FaceImageRef ref,
  Uint8List source,
) {
  final decoded = package.decode(ref).rgba;
  expect(decoded.length, source.length);
  for (var i = 0; i < source.length; i += 4) {
    expect(decoded[i] >> 3, source[i] >> 3);
    expect(decoded[i + 1] >> 2, source[i + 1] >> 2);
    expect(decoded[i + 2] >> 3, source[i + 2] >> 3);
    expect(decoded[i + 3], source[i + 3]);
  }
}

void main() {
  test('a design without live elements keeps its exact bytes', () {
    final bytes = compile();
    expect(
      sha256.convert(bytes).toString(),
      'fbf06f15dde89f2b39244235f4589c9016390dc4dc5e714812fe9ef511a1f516',
    );
  });

  test('the time-only package parses and round-trips every image', () {
    final digits = [for (var i = 0; i < 10; i++) pattern(20 * 30, 2 + i)];
    final package = MoYoungFacePackage.parse(compile(digits: digits));
    expect(package.fonts, hasLength(1));
    expect(package.records.map((r) => r.type), [0x02]);
    expect(package.records.single.fontIds, [0, 0, 0, 0]);
    expect(package.pixelIsRelative, isTrue);
    expect(package.hasLeadingPixel, isFalse);
    expectDecodesTo(package, package.background, pattern(466 * 466, 1));
    expectDecodesTo(package, package.thumbnail, pattern(280 * 280, 3));
    for (var i = 0; i < 10; i++) {
      expectDecodesTo(package, package.fonts.single[i], digits[i]);
    }
  });

  test('a full-face noisy background stays inside the row limits', () {
    final noise = Uint8List(466 * 466 * 4);
    final random = Random(7);
    for (var i = 0; i < noise.length; i++) {
      noise[i] = random.nextInt(256);
    }
    final package = MoYoungFacePackage.parse(compile(background: noise));
    expectDecodesTo(package, package.background, noise);
  });

  group('live elements', () {
    final hr = font(10);
    final small = font(40);
    final elements = [
      FaceLiveElement(
        kind: FaceLiveKind.heartRate,
        positions: const [Point(113, 238)],
        font: hr,
        accessory: sprite(15, 20, 90),
      ),
      FaceLiveElement(
        kind: FaceLiveKind.steps,
        positions: const [Point(234, 358)],
        font: hr,
      ),
      FaceLiveElement(
        kind: FaceLiveKind.calories,
        positions: const [Point(353, 238)],
        font: small,
        alignment: FaceDigitAlignment.left,
      ),
      FaceLiveElement(
        kind: FaceLiveKind.distance,
        positions: const [Point(244, 360)],
        font: small,
        alignment: FaceDigitAlignment.right,
        accessory: sprite(8, 22, 91),
      ),
      FaceLiveElement(
        kind: FaceLiveKind.battery,
        positions: const [Point(138, 296)],
        font: small,
      ),
      FaceLiveElement(
        kind: FaceLiveKind.dayOfMonth,
        positions: const [Point(336, 91), Point(351, 91)],
        font: hr,
      ),
      FaceLiveElement(
        kind: FaceLiveKind.monthNumber,
        positions: const [Point(120, 140), Point(138, 140)],
        font: small,
      ),
      FaceLiveElement(
        kind: FaceLiveKind.weekday,
        positions: const [Point(165, 216)],
        sprites: [for (var i = 0; i < 7; i++) sprite(64, 49, 100 + i)],
      ),
      FaceLiveElement(
        kind: FaceLiveKind.monthName,
        positions: const [Point(192, 54)],
        sprites: [for (var i = 0; i < 12; i++) sprite(81, 41, 120 + i)],
      ),
      FaceLiveElement(
        kind: FaceLiveKind.meridiem,
        positions: const [Point(72, 109), Point(72, 109)],
        sprites: [sprite(101, 32, 140), sprite(101, 32, 141)],
      ),
      FaceLiveElement(
        kind: FaceLiveKind.stepsProgress,
        positions: const [Point(200, 299)],
        sprites: [for (var i = 0; i < 11; i++) sprite(241, 16, 150 + i)],
      ),
      FaceLiveElement(
        kind: FaceLiveKind.caloriesProgress,
        positions: const [Point(20, 20)],
        sprites: [for (var i = 0; i < 11; i++) sprite(50, 16, 170 + i)],
      ),
      FaceLiveElement(
        kind: FaceLiveKind.batteryProgress,
        positions: const [Point(227, 52)],
        sprites: [for (var i = 0; i < 11; i++) sprite(130, 16, 190 + i)],
      ),
      FaceLiveElement(
        kind: FaceLiveKind.hourHand,
        positions: const [Point(215, 82)],
        sprites: [sprite(37, 154, 210)],
      ),
      FaceLiveElement(
        kind: FaceLiveKind.minuteHand,
        positions: const [Point(217, 34)],
        sprites: [sprite(33, 202, 211)],
      ),
      FaceLiveElement(
        kind: FaceLiveKind.secondHand,
        positions: const [Point(224, 9)],
        sprites: [sprite(19, 299, 212)],
      ),
      FaceLiveElement(
        kind: FaceLiveKind.hub,
        positions: const [Point(215, 215)],
        sprites: [sprite(37, 37, 213)],
      ),
    ];

    late MoYoungFacePackage package;
    setUpAll(
      () => package = MoYoungFacePackage.parse(compile(elements: elements)),
    );

    test('emits one record per element in the given order', () {
      expect(package.records.map((r) => r.type), [
        0x02,
        0x23,
        0x06,
        0x07,
        0x09,
        0x08,
        0x15,
        0x0d,
        0x0f,
        0x04,
        0x0e,
        0x11,
        0x12,
        0x12,
        0x12,
        0x0a,
        0x0a,
        0x0a,
        0x00,
      ]);
      expect(package.records.map((r) => r.bytes.length), [
        34,
        10,
        26,
        26,
        17,
        42,
        8,
        12,
        12,
        63,
        198,
        27,
        96,
        96,
        96,
        19,
        19,
        19,
        14,
      ]);
    });

    test('shares fonts and keeps the time digits as font 0', () {
      expect(package.fonts, hasLength(3));
      expect(package.recordsOf(0x06).single.fontIds, [1]);
      expect(package.recordsOf(0x07).single.fontIds, [1]);
      expect(package.recordsOf(0x09).single.fontIds, [2]);
      expect(package.recordsOf(0x0d).single.fontIds, [1, 1]);
      expect(package.recordsOf(0x0f).single.fontIds, [2, 2]);
      expect(package.recordsOf(0x15).single.fontIds, [2]);
    });

    test('writes alignment, positions and image sizes', () {
      expect(package.recordsOf(0x06).single.option, 2);
      expect(package.recordsOf(0x09).single.option, 0);
      expect(package.recordsOf(0x08).single.option, 1);
      expect(package.recordsOf(0x06).single.points, [const Point(113, 238)]);
      expect(package.recordsOf(0x0d).single.points, [
        const Point(336, 91),
        const Point(351, 91),
      ]);
      final point = package.recordsOf(0x08).single.images.single;
      expect([point.width, point.height], [8, 22]);
      expect(package.recordsOf(0x23).single.images.single.width, 15);
      expect(package.recordsOf(0x04).single.images, hasLength(7));
      expect(package.recordsOf(0x0e).single.images, hasLength(12));
      expect(package.recordsOf(0x11).single.points, hasLength(2));
      expect(package.recordsOf(0x11).single.images, hasLength(2));
    });

    test('progress selectors and hand selectors map to their metrics', () {
      expect(package.recordsOf(0x12).map((r) => r.selector), [0, 2, 6]);
      expect(package.recordsOf(0x12).map((r) => r.count), [11, 11, 11]);
      expect(package.recordsOf(0x0a).map((r) => r.selector), [0, 1, 2]);
      expect(package.recordsOf(0x0a).last.points, [
        const Point(224, 9),
        const Point(233, 233),
      ]);
      expect(package.recordsOf(0x00).single.points, [const Point(215, 215)]);
    });

    test('every sprite decodes back to its source', () {
      final spriteRecords = package.records.where((r) => r.images.isNotEmpty);
      final owners = [
        elements[0],
        ...elements.where((e) => e.sprites.isNotEmpty),
      ];
      final withAccessory = elements[3];
      expect(spriteRecords.length, owners.length + 1);
      for (final record in spriteRecords) {
        final sources = switch (record.type) {
          0x23 => [elements[0].accessory!],
          0x08 => [withAccessory.accessory!],
          _ =>
            elements
                .firstWhere(
                  (e) =>
                      e.sprites.length == record.images.length &&
                      e.positions.first == record.points.first,
                )
                .sprites,
        };
        for (var i = 0; i < sources.length; i++) {
          expectDecodesTo(package, record.images[i], sources[i].rgba);
        }
      }
      expectDecodesTo(package, package.fonts[2][7], small.glyphs[7].rgba);
    });

    test('fits capacity and the images tile the file exactly', () {
      final offsets = {for (final i in package.allImages) i.offset: i};
      final sorted = offsets.keys.toList()..sort();
      var end = package.metadataEnd;
      for (final offset in sorted) {
        expect(offset, end);
        end = package.decode(offsets[offset]!).end;
        end += (4 - end % 4) % 4;
      }
      expect(package.data.length, end);
      expect(package.data.length, lessThanOrEqualTo(1572864));
    });
  });

  test('digits shared with the time digits reuse font 0', () {
    final digits = [for (var i = 0; i < 10; i++) pattern(20 * 30, 2 + i)];
    final shared = FaceDigitFont(
      glyphs: [
        for (final d in digits) FaceSprite(rgba: d, width: 20, height: 30),
      ],
    );
    final package = MoYoungFacePackage.parse(
      compile(
        digits: digits,
        elements: [
          FaceLiveElement(
            kind: FaceLiveKind.steps,
            positions: const [Point(100, 300)],
            font: shared,
          ),
        ],
      ),
    );
    expect(package.fonts, hasLength(1));
    expect(package.recordsOf(0x07).single.fontIds, [0]);
  });

  test('rejects malformed elements before producing a package', () {
    void expectRejected(FaceLiveElement element) =>
        expect(() => compile(elements: [element]), throwsArgumentError);
    expectRejected(
      const FaceLiveElement(kind: FaceLiveKind.steps, positions: [Point(1, 1)]),
    );
    expectRejected(
      FaceLiveElement(
        kind: FaceLiveKind.weekday,
        positions: const [Point(1, 1)],
        sprites: [sprite(4, 4, 1)],
      ),
    );
    expectRejected(
      FaceLiveElement(
        kind: FaceLiveKind.hub,
        positions: const [Point(460, 460)],
        sprites: [sprite(37, 37, 1)],
      ),
    );
    expectRejected(
      FaceLiveElement(
        kind: FaceLiveKind.distance,
        positions: const [Point(1, 1)],
        font: font(1),
      ),
    );
    expectRejected(
      FaceLiveElement(
        kind: FaceLiveKind.hub,
        positions: const [Point(0, 0)],
        sprites: [sprite(500, 2, 1)],
      ),
    );
  });

  test('rejects a package above the watch capacity', () {
    final noise = Uint8List(466 * 466 * 4);
    final random = Random(3);
    for (var i = 0; i < noise.length; i++) {
      noise[i] = random.nextInt(256);
    }
    expect(
      () => compile(
        elements: [
          FaceLiveElement(
            kind: FaceLiveKind.stepsProgress,
            positions: const [Point(0, 0)],
            sprites: [
              for (var i = 0; i < 6; i++)
                FaceSprite(
                  rgba: Uint8List.fromList(noise),
                  width: 466,
                  height: 466,
                ),
            ],
          ),
        ],
      ),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('capacity'),
        ),
      ),
    );
  });
}
