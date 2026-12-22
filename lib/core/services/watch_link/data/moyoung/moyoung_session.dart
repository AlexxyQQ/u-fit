import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../error/app_exception.dart';
import '../../domain/entities/watch_link_state.dart';
import '../../domain/entities/watch_session_state.dart';
import '../../domain/entities/watch_value.dart';
import '../../domain/enums/watch_characteristic.dart';
import '../../domain/enums/watch_link_status.dart';
import '../../domain/enums/watch_log_kind.dart';
import '../../domain/enums/watch_session_error.dart';
import '../../domain/enums/watch_session_phase.dart';
import '../../domain/watch_session.dart';
import '../../domain/watch_traffic_log.dart';
import '../../domain/watch_transport.dart';
import 'moyoung_binding.dart';
import 'moyoung_binding_store.dart';
import 'moyoung_command_queue.dart';
import 'moyoung_commands.dart';
import 'moyoung_frame.dart';
import 'moyoung_frame_codec.dart';
import 'moyoung_frame_decoder.dart';

@lazySingleton
class MoYoungSession implements IWatchSession {
  MoYoungSession({
    required IWatchTransport transport,
    required IWatchTrafficLog log,
    required MoYoungBindingStore bindings,
    @ignoreParam DateTime Function() clock = DateTime.now,
  }) : _transport = transport,
       _log = log,
       _bindings = bindings,
       _clock = clock {
    _linkSubscription = transport.linkStates.listen(_onLink);
    _valueSubscription = transport.incoming.listen(_onValue);
  }

  static const Duration settleDelay = Duration(milliseconds: 300);
  static const Duration fragmentDelay = Duration(milliseconds: 15);
  static const Duration replyTimeout = Duration(seconds: 5);
  static const Duration optionalTimeout = Duration(seconds: 2);
  static const Duration confirmationTimeout = Duration(seconds: 60);

  final IWatchTransport _transport;
  final IWatchTrafficLog _log;
  final MoYoungBindingStore _bindings;
  final DateTime Function() _clock;

  final BehaviorSubject<WatchSessionState> _states = BehaviorSubject.seeded(
    const WatchSessionState(),
  );
  // ignore: close_sinks
  final StreamController<MoYoungFrame> _frames = StreamController.broadcast();
  final MoYoungFrameDecoder _decoder = MoYoungFrameDecoder();
  final MoYoungCommandQueue _queue = MoYoungCommandQueue();

  late final StreamSubscription<WatchLinkState> _linkSubscription;
  late final StreamSubscription<WatchValue> _valueSubscription;
  int _generation = 0;
  int _maxMessageLength = 0;
  Set<int> _supportedTypes = const {};

  @override
  WatchSessionState get state => _states.value;

  @override
  Stream<WatchSessionState> get states => _states.stream.distinct();

  Stream<MoYoungFrame> get frames => _frames.stream;

  int get connectionGeneration => _generation;

  int get maxMessageLength => _maxMessageLength;

  Set<int> get supportedTypes => _supportedTypes;

  int get firmwareCode =>
      MoYoungCommands.firmwareCode(firmware: state.firmware);

  int get chunkSize => MoYoungFrameCodec.chunkSize(mtu: _transport.mtu);

  @disposeMethod
  Future<void> dispose() async {
    _generation++;
    await _linkSubscription.cancel();
    await _valueSubscription.cancel();
  }

  void requireReady() {
    if (!state.phase.isReady) {
      throw const UnknownException(debugMessage: 'Watch is not ready');
    }
  }

  Future<void> send({
    required int command,
    List<int> payload = const [],
    int? chunk,
  }) async {
    if (MoYoungCommands.isForbidden(command: command, payload: payload)) {
      throw const ValidationException(
        debugMessage: 'Destructive command refused',
      );
    }
    final size = chunk ?? chunkSize;
    final frame = MoYoungFrameCodec.encode(
      command: command,
      payload: payload,
      chunk: size,
    );
    final parts = MoYoungFrameCodec.split(bytes: frame, chunk: size);
    await _queue.run(
      pause: MoYoungCommands.pauseAfter(command: command),
      task: () async {
        _log.add(
          kind: WatchLogKind.sent,
          text: 'fee2 ${_describe(command: command, frame: frame)}',
        );
        for (final (index, part) in parts.indexed) {
          if (index > 0) {
            await Future<void>.delayed(fragmentDelay);
          }
          await _transport.write(
            characteristic: WatchCharacteristic.command,
            bytes: part,
          );
        }
      },
    );
  }

  Future<void> writeFileData({
    required Uint8List block,
    required bool Function() shouldContinue,
  }) async {
    for (final part in MoYoungFrameCodec.split(
      bytes: block,
      chunk: chunkSize,
    )) {
      if (!shouldContinue()) {
        return;
      }
      await _queue.run(
        pause: fragmentDelay,
        task: () async {
          if (shouldContinue()) {
            await _transport.write(
              characteristic: WatchCharacteristic.fileData,
              bytes: part,
            );
          }
        },
      );
    }
  }

  Future<MoYoungFrame> request({
    required int command,
    required bool Function(MoYoungFrame frame) matches,
    List<int> payload = const [],
    Duration timeout = replyTimeout,
    int? chunk,
  }) async {
    final reply = Completer<MoYoungFrame>();
    final subscription = frames.listen((frame) {
      if (!reply.isCompleted && matches(frame)) {
        reply.complete(frame);
      }
    });
    try {
      await send(command: command, payload: payload, chunk: chunk);
      return await reply.future.timeout(
        timeout,
        onTimeout: () => throw RequestTimeoutException(
          debugMessage: 'No reply to 0x${command.toRadixString(16)}',
        ),
      );
    } finally {
      await subscription.cancel();
    }
  }

  @override
  Future<void> sendRaw({required List<int> frame}) async {
    if (MoYoungFrameCodec.declaredLength(bytes: frame) != frame.length) {
      throw const ValidationException(debugMessage: 'Not a complete frame');
    }
    await send(
      command: frame[4],
      payload: frame.sublist(MoYoungFrameCodec.headerLength),
    );
  }

  String _describe({required int command, required List<int> frame}) =>
      command == MoYoungCommands.bind
      ? '${MoYoungFrameCodec.hex(bytes: frame.sublist(0, 6))} '
            '[binding id and code hidden]'
      : MoYoungFrameCodec.hex(bytes: frame);

  void _onLink(WatchLinkState link) {
    final id = link.deviceId;
    _generation++;
    _queue.clear();
    _decoder.reset();
    _maxMessageLength = 0;
    _supportedTypes = const {};
    switch (link.status) {
      case WatchLinkStatus.connected when id != null:
        _log.add(kind: WatchLogKind.info, text: 'link connected');
        unawaited(_handshake(deviceId: id, generation: _generation));
      case WatchLinkStatus.connecting:
        _emit(const WatchSessionState(phase: WatchSessionPhase.connecting));
      case WatchLinkStatus.connected:
      case WatchLinkStatus.disconnected:
      case WatchLinkStatus.disconnecting:
        _emit(const WatchSessionState());
    }
  }

  void _onValue(WatchValue value) {
    switch (value.characteristic) {
      case WatchCharacteristic.notify:
        final frame = _decoder.feed(bytes: value.bytes);
        final isKnown =
            frame == null || MoYoungCommands.understood.contains(frame.command);
        _log.add(
          kind: isKnown ? WatchLogKind.received : WatchLogKind.unknown,
          text: 'fee3 ${MoYoungFrameCodec.hex(bytes: value.bytes)}',
        );
        if (frame != null) {
          _frames.add(frame);
        }
      case WatchCharacteristic.battery:
        if (value.bytes.isNotEmpty) {
          _emit(state.copyWith(battery: value.bytes.first));
        }
      case WatchCharacteristic.steps:
      case WatchCharacteristic.heartRate:
      case WatchCharacteristic.command:
      case WatchCharacteristic.fileData:
      case WatchCharacteristic.protocolVersion:
        return;
    }
  }

  Future<void> _handshake({
    required String deviceId,
    required int generation,
  }) async {
    bool isStale() => generation != _generation;
    _emit(const WatchSessionState(phase: WatchSessionPhase.handshaking));
    try {
      await Future<void>.delayed(settleDelay);
      if (isStale()) {
        return;
      }
      final protocol = await _protocolVersion();
      if (isStale()) {
        return;
      }
      if (protocol == null) {
        _fail(reason: WatchSessionError.noProtocolReply);
        return;
      }
      _emit(state.copyWith(protocolVersion: protocol));
      if (protocol != 'MOYOUNG-V2' && protocol != 'MOYOUNG-V3') {
        _fail(reason: WatchSessionError.unsupportedProtocol);
        return;
      }
      await _transport.requestMtu();
      if (isStale()) {
        return;
      }
      _emit(state.copyWith(mtu: _transport.mtu));
      await send(command: MoYoungCommands.fileSupport, payload: const [0x0e]);
      final bindError = await _bind(deviceId: deviceId, isStale: isStale);
      if (isStale()) {
        return;
      }
      if (bindError != null) {
        _fail(reason: bindError);
        return;
      }
      await _syncClock();
      final isNormalMode = await _isNormalMode();
      if (isStale()) {
        return;
      }
      if (!isNormalMode) {
        _fail(reason: WatchSessionError.firmwareUpdateMode);
        return;
      }
      await _readWatchDetails(isStale: isStale);
      if (isStale()) {
        return;
      }
      _emit(state.copyWith(phase: WatchSessionPhase.ready));
      _log.add(
        kind: WatchLogKind.info,
        text:
            'handshake ready: $protocol ${state.firmware} mtu ${state.mtu} '
            'maxMessage $_maxMessageLength types $_supportedTypes',
      );
    } on AppException catch (e) {
      if (!isStale()) {
        _log.add(kind: WatchLogKind.error, text: 'handshake: $e');
        _fail(reason: WatchSessionError.linkError);
      }
    }
  }

  Future<String?> _protocolVersion() async {
    final reply = await _optional(
      reply: () => request(
        command: MoYoungCommands.version,
        payload: const [0],
        chunk: MoYoungFrameCodec.shortChunk,
        matches: (f) =>
            f.isReply(to: MoYoungCommands.version, prefix: const [0]),
      ),
    );
    if (reply != null) {
      return ascii.decode(reply.payload.sublist(1), allowInvalid: true);
    }
    final value = await _transport.read(
      characteristic: WatchCharacteristic.protocolVersion,
    );
    return value.isEmpty ? null : ascii.decode(value, allowInvalid: true);
  }

  Future<WatchSessionError?> _bind({
    required String deviceId,
    required bool Function() isStale,
  }) async {
    final binding = await _bindings.load(deviceId: deviceId);
    final result = Completer<MoYoungFrame>();
    final waiting = Completer<void>();
    final subscription = frames.listen((frame) {
      if (frame.isReply(
            to: MoYoungCommands.bindResult,
            prefix: const [MoYoungCommands.bindSubCommand],
          ) &&
          !result.isCompleted) {
        result.complete(frame);
      } else if (frame.isReply(
            to: MoYoungCommands.bind,
            prefix: const [MoYoungCommands.bindSubCommand, 0xff],
          ) &&
          !waiting.isCompleted) {
        waiting.complete();
      }
    });
    try {
      await send(
        command: MoYoungCommands.bind,
        payload: MoYoungCommands.bindPayload(
          id: binding.id,
          hasCode: binding.hasCode,
          code: binding.code,
        ),
      );
      await Future.any<void>([
        result.future,
        waiting.future,
        Future<void>.delayed(replyTimeout),
      ]);
      if (isStale()) {
        return null;
      }
      if (!result.isCompleted && waiting.isCompleted) {
        _emit(state.copyWith(phase: WatchSessionPhase.awaitingConfirmation));
        await Future.any<void>([
          result.future,
          Future<void>.delayed(confirmationTimeout),
        ]);
        if (isStale()) {
          return null;
        }
        _emit(state.copyWith(phase: WatchSessionPhase.handshaking));
      }
      if (!result.isCompleted) {
        return WatchSessionError.bindTimeout;
      }
      final reply = await result.future;
      if (reply.payload.length < 2 || reply.payload[1] != 1) {
        return WatchSessionError.bindRejected;
      }
      await _bindings.save(
        deviceId: deviceId,
        binding: MoYoungBinding(
          id: binding.id,
          code: binding.code,
          hasCode: true,
        ),
      );
      return null;
    } finally {
      await subscription.cancel();
    }
  }

  Future<void> _syncClock() async {
    final now = _clock();
    await send(
      command: MoYoungCommands.time,
      payload: MoYoungCommands.timePayload(localTime: now),
    );
    final zone = MoYoungCommands.timeZonePayload(offset: now.timeZoneOffset);
    await send(command: MoYoungCommands.extended, payload: zone);
    await send(command: MoYoungCommands.extended, payload: zone);
  }

  Future<bool> _isNormalMode() async {
    final reply = await _optional(
      reply: () => request(
        command: MoYoungCommands.version,
        payload: const [2, 0, 0],
        matches: (f) =>
            f.isReply(to: MoYoungCommands.version, prefix: const [2]),
        timeout: optionalTimeout,
      ),
    );
    return reply == null || reply.payload.length < 2 || reply.payload[1] != 1;
  }

  Future<void> _readWatchDetails({required bool Function() isStale}) async {
    final firmware = await _query(
      command: MoYoungCommands.version,
      payload: const [1],
      prefix: const [1],
    );
    if (firmware != null && !isStale()) {
      _emit(
        state.copyWith(
          firmware: ascii.decode(
            firmware.payload.sublist(1),
            allowInvalid: true,
          ),
        ),
      );
    }
    await _query(
      command: MoYoungCommands.deviceInfo,
      payload: const [0],
      prefix: const [0],
    );
    final types = await _query(
      command: MoYoungCommands.capabilities,
      payload: const [0x14, 0],
      prefix: const [0x14, 0],
    );
    if (types != null && types.payload.length > 3 && !isStale()) {
      _supportedTypes = types.payload.skip(3).take(types.payload[2]).toSet();
    }
    final length = await _query(
      command: MoYoungCommands.extended,
      payload: const [0x0b],
      prefix: const [0x0b],
    );
    if (length != null && length.payload.length >= 3 && !isStale()) {
      _maxMessageLength = MoYoungCommands.readU16le(
        bytes: length.payload,
        offset: 1,
      );
    }
    if (isStale()) {
      return;
    }
    await send(command: MoYoungCommands.otherMessages, payload: const [1]);
    await _readBattery(isStale: isStale);
  }

  Future<MoYoungFrame?> _query({
    required int command,
    required List<int> payload,
    required List<int> prefix,
  }) => _optional(
    reply: () => request(
      command: command,
      payload: payload,
      matches: (f) => f.isReply(to: command, prefix: prefix),
      timeout: optionalTimeout,
    ),
  );

  Future<void> _readBattery({required bool Function() isStale}) async {
    try {
      final value = await _transport.read(
        characteristic: WatchCharacteristic.battery,
      );
      await _transport.subscribe(characteristic: WatchCharacteristic.battery);
      if (value.isNotEmpty && !isStale()) {
        _emit(state.copyWith(battery: value.first));
      }
    } on AppException catch (e) {
      _log.add(kind: WatchLogKind.info, text: 'battery unavailable: $e');
    }
  }

  Future<MoYoungFrame?> _optional({
    required Future<MoYoungFrame> Function() reply,
  }) async {
    try {
      return await reply();
    } on RequestTimeoutException catch (e) {
      _log.add(kind: WatchLogKind.info, text: e.debugMessage ?? 'no reply');
      return null;
    }
  }

  void _fail({required WatchSessionError reason}) {
    _log.add(kind: WatchLogKind.error, text: 'handshake ${reason.name}');
    _emit(state.failed(reason: reason));
  }

  void _emit(WatchSessionState next) => _states.add(next);
}
