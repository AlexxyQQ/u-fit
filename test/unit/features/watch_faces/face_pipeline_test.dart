import 'dart:async';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_crc16.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_dial_compiler.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_frame.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_session.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_watch_face_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/custom_face_pixels.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_background.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_hand.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_ring.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_text.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_time.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_fill.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_hand_shape.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_info_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_ring_look.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_ring_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_time_layout.dart';
import 'package:ultima_companion/features/watch_faces/presentation/rendering/face_design_renderer.dart';
import 'package:ultima_companion/features/watch_faces/presentation/templates/face_templates.dart';

import '../../../helpers/moyoung_face_package_parser.dart';

const int _side = 466;
const int _capacity = 1572864;
const int _faceId = 4242;
const int _blockLength = 10240;

/// Plays the watch side of an upload: asks for each block in turn, then
/// reports the checksum of what it received.
class _RecordingSession extends Fake implements MoYoungSession {
  final controller = StreamController<MoYoungFrame>.broadcast();
  final writes = <MoYoungFrame>[];
  final received = BytesBuilder(copy: false);
  int _announced = 0;
  int _blocks = 0;
  int activeId = 0;
  int slot = 1;

  @override
  int get connectionGeneration => 1;

  @override
  Stream<MoYoungFrame> get frames => controller.stream;

  @override
  Stream<WatchSessionState> get states => const Stream.empty();

  @override
  void requireReady() {}

  @override
  Future<MoYoungFrame> request({
    required int command,
    required bool Function(MoYoungFrame frame) matches,
    List<int> payload = const [],
    Duration timeout = MoYoungSession.replyTimeout,
    int? chunk,
  }) async {
    final frame = MoYoungFrame(
      command: command,
      payload: switch (command) {
        0xb4 => [
          0x10,
          ...[for (var i = 0; i < 4; i++) (activeId >> (8 * i)) & 255],
          0,
          0,
          0x18,
          0,
          88,
        ],
        0xba => [1, _blockLength & 0xff, _blockLength >> 8],
        0x29 => [slot],
        _ => throw StateError('Unexpected query $command'),
      },
    );
    expect(matches(frame), isTrue);
    return frame;
  }

  @override
  Future<void> send({
    required int command,
    List<int> payload = const [],
    int? chunk,
  }) async {
    writes.add(MoYoungFrame(command: command, payload: payload));
    if (command == 0x74 && _announced == 0) {
      _announced = ByteData.sublistView(
        Uint8List.fromList(payload),
      ).getUint32(0);
      controller.add(const MoYoungFrame(command: 0x74, payload: [0, 0]));
    }
    if (command == 0xb4) {
      activeId = ByteData.sublistView(
        Uint8List.fromList(payload),
        1,
      ).getUint32(0, Endian.little);
    }
    if (command == 0x19) {
      slot = payload.single;
    }
  }

  @override
  Future<void> writeFileData({
    required Uint8List block,
    required bool Function() shouldContinue,
  }) async {
    received.add(block);
    _blocks++;
    final bytes = received.toBytes();
    if (bytes.length < _announced) {
      controller.add(
        MoYoungFrame(command: 0x74, payload: [_blocks >> 8, _blocks & 255]),
      );
      return;
    }
    final crc = MoYoungCrc16.compute(bytes: bytes);
    controller.add(
      MoYoungFrame(command: 0x74, payload: [0xff, 0xff, crc >> 8, crc & 255]),
    );
  }
}

class _Built {
  _Built({required this.pixels, required this.bytes, required this.package});
  final CustomFacePixels pixels;
  final Uint8List bytes;
  final MoYoungFacePackage package;
}

Uint8List _compile(CustomFacePixels pixels) => MoyoungDialCompiler.compile(
  backgroundRgba: pixels.background,
  digitRgba: pixels.digits,
  digitWidth: pixels.digitWidth,
  digitHeight: pixels.digitHeight,
  positions: pixels.positions,
  thumbnailRgba: pixels.thumbnail,
  elements: pixels.elements,
);

Future<_Built> _build(FaceDesign design) async {
  final pixels = await FaceDesignRenderer.render(
    design: design,
    accent: Colors.orange,
  );
  final bytes = _compile(pixels);
  return _Built(
    pixels: pixels,
    bytes: bytes,
    package: MoYoungFacePackage.parse(bytes),
  );
}

/// What the design says the watch must draw live, in record order.
List<int> _expectedRecords(FaceDesign design) {
  final hands = [
    design.hourHand,
    design.minHand,
    design.secHand,
  ].where((hand) => hand.shape != FaceHandShape.none).length;
  return [
    0x02,
    for (final ring in [design.ring1, design.ring2])
      if (const {
        FaceRingSource.steps,
        FaceRingSource.calories,
        FaceRingSource.battery,
      }.contains(ring.source))
        0x12,
    for (final slot in [design.top, design.bottom, design.left, design.right])
      ...switch (slot.source) {
        FaceInfoSource.steps => [0x07],
        FaceInfoSource.heart => [0x06],
        FaceInfoSource.calories => [0x09],
        FaceInfoSource.distance => [0x08],
        FaceInfoSource.battery => [0x15],
        FaceInfoSource.date => [0x04, 0x0d],
        FaceInfoSource.month => [0x0d, 0x0e],
        _ => <int>[],
      },
    for (var i = 0; i < hands; i++) 0x0a,
    if (hands > 0 && design.capSize > 0) 0x00,
  ];
}

void _expectInsideFace(MoYoungFacePackage package) {
  void inside(Point<int> at, int width, int height, String what) {
    expect(at.x, greaterThanOrEqualTo(0), reason: '$what x');
    expect(at.y, greaterThanOrEqualTo(0), reason: '$what y');
    expect(at.x + width, lessThanOrEqualTo(_side), reason: '$what right edge');
    expect(
      at.y + height,
      lessThanOrEqualTo(_side),
      reason: '$what bottom edge',
    );
  }

  const digitsOf = {0x06: 3, 0x07: 5, 0x08: 3, 0x09: 4, 0x15: 3};
  for (final record in package.records) {
    final what = 'record 0x${record.type.toRadixString(16)}';
    final glyphs = [for (final id in record.fontIds) package.fonts[id].first];
    switch (record.type) {
      case 0x02:
        for (final (i, at) in record.points.indexed) {
          inside(at, glyphs[i].width, glyphs[i].height, '$what digit $i');
        }
      case 0x0d:
        for (final (i, at) in record.points.indexed) {
          inside(at, glyphs[i].width, glyphs[i].height, '$what digit $i');
        }
      case 0x06 || 0x07 || 0x08 || 0x09 || 0x15:
        final glyph = glyphs.single;
        final dot = record.type == 0x08 ? record.images.single.width : 0;
        final width = digitsOf[record.type]! * glyph.width + dot;
        final at = record.points.single;
        final left = switch (record.option) {
          2 => at.x - width ~/ 2,
          1 => at.x - width,
          _ => at.x,
        };
        inside(Point(left, at.y), width, glyph.height, what);
      case 0x0a:
        final image = record.images.single;
        inside(record.points.first, image.width, image.height, what);
        expect(record.points.last.x, inInclusiveRange(0, _side), reason: what);
        expect(record.points.last.y, inInclusiveRange(0, _side), reason: what);
      case 0x23 || 0x0e || 0x04 || 0x12 || 0x00:
        if (record.type != 0x23) {
          for (final image in record.images) {
            inside(record.points.first, image.width, image.height, what);
          }
        }
      default:
        fail('Unexpected record $what');
    }
    for (final image in record.images) {
      expect(image.width, inInclusiveRange(1, _side), reason: what);
      expect(image.height, inInclusiveRange(1, _side), reason: what);
    }
  }
}

Future<void> _expectUploads(_Built built) async {
  final session = _RecordingSession();
  final protocol = MoYoungWatchFaceProtocol(
    session: session,
    settle: Duration.zero,
  );
  final progress = await protocol
      .installCustomFace(bytes: built.bytes, faceId: _faceId)
      .toList();
  await session.controller.close();
  expect(progress.last, 1);
  expect(session.received.toBytes(), built.bytes);
  final announced = session.writes.first;
  expect(announced.command, 0x74);
  expect(
    ByteData.sublistView(Uint8List.fromList(announced.payload)).getUint32(0),
    built.bytes.length,
  );
  final writes = session.writes.map((w) => w.command).toList();
  expect(writes, [0x74, 0x74, 0xb4, 0x19]);
  expect(session.writes[1].payload, [0, 0, 0, 0], reason: 'CRC accepted');
  expect(session.writes[2].payload, [0x11, _faceId & 255, _faceId >> 8, 0, 0]);
  expect(session.writes[3].payload, [7]);
}

Future<void> _expectWorks(String name, FaceDesign design) async {
  final first = await _build(design);
  final bytes = first.bytes;
  expect(bytes.length, lessThan(_capacity), reason: name);
  expect(first.pixels.positions, hasLength(4), reason: name);
  expect(first.pixels.digits, hasLength(10), reason: name);
  expect(first.package.records.map((r) => r.type), _expectedRecords(design));
  expect(
    first.package.records.first.type,
    0x02,
    reason: 'time is always present',
  );
  _expectInsideFace(first.package);
  await _expectUploads(first);
  final again = await _build(design);
  expect(again.bytes, bytes, reason: '$name renders deterministically');
  final isolated = await Isolate.run(() => _compile(first.pixels));
  expect(isolated, bytes, reason: '$name compiles the same off the UI isolate');
}

Future<Uint8List> _noisePhoto({required int side}) async {
  final random = Random(7);
  final rgba = Uint8List(side * side * 4);
  for (var i = 0; i < rgba.length; i++) {
    rgba[i] = i % 4 == 3 ? 255 : random.nextInt(256);
  }
  final done = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    rgba,
    side,
    side,
    ui.PixelFormat.rgba8888,
    done.complete,
  );
  final image = await done.future;
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return Uint8List.sublistView(png!);
}

const FaceHand _none = FaceHand(
  length: 40,
  width: 4,
  shape: FaceHandShape.none,
);

void main() {
  final sizes = <String, int>{};

  tearDownAll(() {
    for (final entry in sizes.entries) {
      debugPrint('package ${entry.key}: ${entry.value} bytes');
    }
  });

  group('ready-made templates', () {
    for (final template in FaceTemplates.all) {
      testWidgets('${template.id} applies end to end', (tester) async {
        await tester.runAsync(() async {
          await _expectWorks(template.id, template.design);
          sizes[template.id] = (await _build(template.design)).bytes.length;
        });
      });
    }
  });

  group('stress designs', () {
    const busy = FaceDesign(
      ring1: FaceRing(
        radius: 98,
        width: 12,
        source: FaceRingSource.steps,
        look: FaceRingLook.dashed,
      ),
      ring2: FaceRing(radius: 80, width: 12, source: FaceRingSource.battery),
      top: FaceText(source: FaceInfoSource.steps, y: -48, size: 20),
      bottom: FaceText(source: FaceInfoSource.heart, y: 46, size: 20),
      left: FaceText(source: FaceInfoSource.calories, x: -48, size: 20),
      right: FaceText(source: FaceInfoSource.distance, x: 48, size: 20),
      hourHand: FaceHand(length: 90, width: 14),
      minHand: FaceHand(length: 100, width: 10),
      secHand: FaceHand(length: 100, width: 4, tail: 30),
    );
    final designs = <String, FaceDesign>{
      'two rings, three hands, four live numbers': busy,
      'hidden time': const FaceDesign(
        time: FaceTime(layout: FaceTimeLayout.hidden, x: 60, y: -60),
      ),
      'hidden time with the busy face': busy.copyWith(
        time: const FaceTime(layout: FaceTimeLayout.hidden),
      ),
      'stacked time at size 80': const FaceDesign(
        time: FaceTime(layout: FaceTimeLayout.stacked, size: 80),
      ),
      'side by side time at size 80': const FaceDesign(
        time: FaceTime(size: 80, spacing: 12),
      ),
      'extreme positions near every edge': busy.copyWith(
        time: const FaceTime(size: 60, x: 100, y: 100),
        top: const FaceText(
          source: FaceInfoSource.distance,
          x: -100,
          y: -100,
          size: 30,
        ),
        bottom: const FaceText(
          source: FaceInfoSource.steps,
          x: 100,
          y: 100,
          size: 30,
        ),
        left: const FaceText(source: FaceInfoSource.date, x: -100, y: 100),
        right: const FaceText(source: FaceInfoSource.month, x: 100, y: -100),
      ),
      'oversized live text': busy.copyWith(
        top: const FaceText(source: FaceInfoSource.steps, size: 90),
        bottom: const FaceText(source: FaceInfoSource.distance, size: 120),
        left: const FaceText(source: FaceInfoSource.date, size: 100, x: -100),
      ),
      'tiny sizes everywhere': busy.copyWith(
        time: const FaceTime(size: 0.5),
        top: const FaceText(source: FaceInfoSource.steps, size: 0.5),
        bottom: const FaceText(source: FaceInfoSource.date, size: 0.5),
        ring1: const FaceRing(
          radius: 1,
          width: 0.1,
          source: FaceRingSource.steps,
        ),
        hourHand: const FaceHand(length: 0.2, width: 0.1),
        capSize: 0.1,
      ),
      'hands longer than the face': const FaceDesign(
        hourHand: FaceHand(length: 400, width: 60),
        minHand: FaceHand(length: 400, width: 5, tail: 400),
        secHand: FaceHand(length: 5, width: 400, tail: -50),
        capSize: 300,
      ),
    };
    for (final MapEntry(:key, :value) in designs.entries) {
      testWidgets('$key applies end to end', (tester) async {
        await tester.runAsync(() async {
          await _expectWorks(key, value);
          sizes[key] = (await _build(value)).bytes.length;
        });
      });
    }

    testWidgets('a large photo background applies end to end', (tester) async {
      await tester.runAsync(() async {
        final photo = await _noisePhoto(side: 1600);
        final design = busy.copyWith(
          background: FaceBackground(fill: FaceFill.photo, photo: photo),
        );
        await _expectWorks('photo', design);
        sizes['noise photo'] = (await _build(design)).bytes.length;
      });
    });

    testWidgets('a stacked time over a photo applies end to end', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final photo = await _noisePhoto(side: 700);
        await _expectWorks(
          'stacked photo',
          FaceDesign(
            background: FaceBackground(fill: FaceFill.photo, photo: photo),
            time: const FaceTime(layout: FaceTimeLayout.stacked, size: 80),
            hourHand: _none,
            minHand: _none,
            secHand: _none,
          ),
        );
      });
    });
  });

  group('live time slot', () {
    testWidgets('hidden time sends four transparent 8x8 sprites', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final built = await _build(
          const FaceDesign(time: FaceTime(layout: FaceTimeLayout.hidden)),
        );
        final time = built.package.recordsOf(0x02).single;
        expect(time.points, hasLength(4));
        expect(time.fontIds, [0, 0, 0, 0]);
        for (final glyph in built.package.fonts.first) {
          expect((glyph.width, glyph.height), (8, 8));
          final decoded = built.package.decode(glyph).rgba;
          for (var i = 3; i < decoded.length; i += 4) {
            expect(decoded[i], 0);
          }
        }
      });
    });

    testWidgets('two different designs never share a font', (tester) async {
      await tester.runAsync(() async {
        const first = FaceDesign(
          top: FaceText(
            source: FaceInfoSource.steps,
            y: -48,
            colour: '#ff0000',
          ),
          bottom: FaceText(),
        );
        final second = first.copyWith(
          top: first.top.copyWith(colour: '#00ff00'),
        );
        final a = await _build(first);
        final b = await _build(second);
        expect(a.bytes, isNot(b.bytes));
        final fontsA = a.package.fonts;
        expect(fontsA, hasLength(2), reason: 'time font plus the steps font');
        final red = a.package.decode(fontsA[1][8]).rgba;
        final green = b.package.decode(b.package.fonts[1][8]).rgba;
        expect(red, isNot(green));
        expect(await _build(first).then((built) => built.bytes), a.bytes);
      });
    });

    testWidgets('identical live fonts are stored once, distinct ones apart', (
      tester,
    ) async {
      await tester.runAsync(() async {
        const same = FaceDesign(
          top: FaceText(source: FaceInfoSource.steps, y: -48),
          bottom: FaceText(source: FaceInfoSource.calories, y: 46),
        );
        final shared = await _build(same);
        expect(shared.package.fonts, hasLength(2));
        final apart = await _build(
          same.copyWith(bottom: same.bottom.copyWith(size: 14)),
        );
        expect(apart.package.fonts, hasLength(3));
        expect(
          apart.package.fonts[1].first.offset,
          isNot(apart.package.fonts[2].first.offset),
        );
      });
    });
  });
}
