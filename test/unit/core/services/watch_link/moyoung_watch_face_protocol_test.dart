import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_crc16.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_frame.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_session.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_watch_face_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';

class _FaceSession extends Fake implements MoYoungSession {
  final controller = StreamController<MoYoungFrame>.broadcast();
  final writes = <MoYoungFrame>[];
  final writeTimes = <Stopwatch>[];
  bool confirmsActivation = true;
  int template = 88;
  int activeId = 0;
  int slot = 1;
  Completer<void>? storageGate;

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
    if (command == 0xb4) {
      await storageGate?.future;
    }
    final frame = MoYoungFrame(
      command: command,
      payload: switch (command) {
        0xb4 => [0x10, activeId & 0xff, 0, 0, 0, 0, 0, 0x18, 0, template],
        0xba => [1, 0, 0x28],
        0x29 => [slot],
        _ => throw StateError('Unexpected query'),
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
    writeTimes.add(Stopwatch()..start());
    if (command == 0x74 && payload.last == 16) {
      controller.add(const MoYoungFrame(command: 0x74, payload: [0, 0]));
    }
    if (command == 0xb4 && confirmsActivation) {
      activeId = payload[1];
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
    expect(shouldContinue(), isTrue);
    final crc = MoYoungCrc16.compute(bytes: block);
    controller.add(
      MoYoungFrame(command: 0x74, payload: [0xff, 0xff, crc >> 8, crc & 255]),
    );
  }
}

void main() {
  test('restyles the photo face with the frame verified on the E500', () async {
    final session = _FaceSession();
    final layout = MoYoungWatchFaceProtocol.parseLayout(
      payload: [
        0,
        1,
        4,
        0xff,
        0xff,
        ...List.filled(32, 0x30),
        1,
        0xd2,
        1,
        0x18,
        1,
        0xd2,
        1,
        0x18,
        0xff,
      ],
    );

    await MoYoungWatchFaceProtocol(session: session).setPhotoStyle(
      layout: layout.copyWith(
        timePosition: 1,
        topContent: 3,
        bottomContent: 1,
        textColor: 0x07e0,
      ),
    );

    expect(session.writes.single.command, 0x38);
    expect(session.writes.single.payload, [
      1,
      3,
      1,
      0x07,
      0xe0,
      ...List.filled(32, 0x30),
    ]);
  });

  late _FaceSession session;
  late MoYoungWatchFaceProtocol protocol;
  late Uint8List data;

  setUp(() {
    session = _FaceSession();
    protocol = MoYoungWatchFaceProtocol(
      session: session,
      settle: Duration.zero,
    );
    data = Uint8List(16)..setAll(0, [0x23, 0, 0xff, 0xff]);
  });

  tearDown(() => session.controller.close());

  test('completes after checksum, activation and slot readback', () async {
    final progress = await protocol
        .installCustomFace(bytes: data, faceId: 42)
        .toList();
    expect(progress.last, 1);
    expect(progress.take(progress.length - 1), everyElement(lessThan(1)));
    expect(session.writes, const [
      MoYoungFrame(command: 0x74, payload: [0, 0, 0, 16]),
      MoYoungFrame(command: 0x74, payload: [0, 0, 0, 0]),
      MoYoungFrame(command: 0xb4, payload: [0x11, 42, 0, 0, 0]),
      MoYoungFrame(command: 0x19, payload: [7]),
    ]);
  });

  test('selects the downloaded slot even when it is already shown', () async {
    session.slot = 7;
    await protocol.installCustomFace(bytes: data, faceId: 42).toList();
    expect(
      session.writes.last,
      const MoYoungFrame(command: 0x19, payload: [7]),
    );
  });

  test('selects a built-in slot with a single frame', () async {
    await protocol.selectSlot(slot: 3);
    expect(session.writes, const [
      MoYoungFrame(command: 0x19, payload: [3]),
    ]);
  });

  test('refuses slots the firmware does not have', () async {
    await expectLater(
      protocol.selectSlot(slot: 8),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      protocol.selectSlot(slot: 0),
      throwsA(isA<ValidationException>()),
    );
    expect(session.writes, isEmpty);
  });

  test('refuses slot 7 when no downloaded face is installed', () async {
    await expectLater(
      protocol.selectSlot(slot: 7),
      throwsA(isA<ValidationException>()),
    );
    expect(session.writes, isEmpty);
  });

  test('activates the installed downloaded face before slot 7', () async {
    session.activeId = 42;
    await protocol.selectSlot(slot: 7);
    expect(session.writes, const [
      MoYoungFrame(command: 0xb4, payload: [0x11, 42, 0, 0, 0]),
      MoYoungFrame(command: 0x19, payload: [7]),
    ]);
  });

  test('waits for the watch to commit the file before activating', () async {
    protocol = MoYoungWatchFaceProtocol(
      session: session,
      settle: const Duration(milliseconds: 200),
    );
    await protocol.installCustomFace(bytes: data, faceId: 42).toList();
    final verdict = session.writeTimes[1].elapsed;
    final activation = session.writeTimes[2].elapsed;
    expect(
      verdict - activation,
      greaterThanOrEqualTo(const Duration(milliseconds: 190)),
    );
  });

  test('fails when the watch cannot confirm activation', () async {
    session.confirmsActivation = false;
    await expectLater(
      protocol.installCustomFace(bytes: data, faceId: 42).toList(),
      throwsA(isA<ParseException>()),
    );
  });

  test('rejects an unsupported watch before writing any bytes', () async {
    session.template = 89;
    await expectLater(
      protocol.installCustomFace(bytes: data, faceId: 42).toList(),
      throwsA(isA<ValidationException>()),
    );
    expect(session.writes, isEmpty);
  });

  test('holds the upload lock during capability negotiation', () async {
    final gate = session.storageGate = Completer<void>();
    final first = protocol.installCustomFace(bytes: data, faceId: 42).toList();
    await Future<void>.delayed(Duration.zero);
    await expectLater(
      protocol.uploadFaceFile(bytes: data).toList(),
      throwsA(isA<UnknownException>()),
    );
    final cancelled = expectLater(
      first,
      throwsA(isA<RequestCancelledException>()),
    );
    await protocol.cancelUpload();
    gate.complete();
    await cancelled;
    expect(session.writes, isEmpty);

    final retry = await protocol
        .installCustomFace(bytes: data, faceId: 42)
        .last;
    expect(retry, 1);
  });
}
