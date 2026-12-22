import 'dart:convert';
import 'dart:math';

import 'package:injectable/injectable.dart';

import '../../../../error/app_exception.dart';
import '../../domain/entities/watch_protocol_event.dart';
import '../../domain/entities/watch_weather.dart';
import '../../domain/enums/watch_media_key.dart';
import '../../domain/watch_protocol.dart';
import 'moyoung_commands.dart';
import 'moyoung_frame.dart';
import 'moyoung_message_types.dart';
import 'moyoung_session.dart';
import 'moyoung_text.dart';
import 'moyoung_weather.dart';

@LazySingleton(as: IWatchProtocol)
class MoYoungWatchProtocol implements IWatchProtocol {
  MoYoungWatchProtocol({required MoYoungSession session}) : _session = session;

  static const int callerNameLimit = 20;
  static const int _maxTextBytes = 480;
  static const Duration weatherCooldown = Duration(seconds: 30);

  /// Button codes the watch sends with the phone control command.
  static const Map<int, WatchMediaKey> _mediaKeys = {
    0: WatchMediaKey.playPause,
    1: WatchMediaKey.previous,
    2: WatchMediaKey.next,
    4: WatchMediaKey.volumeUp,
    5: WatchMediaKey.volumeDown,
    6: WatchMediaKey.play,
    7: WatchMediaKey.pause,
  };

  final MoYoungSession _session;
  Future<void> _weatherTail = Future<void>.value();
  String? _lastWeather;
  int _lastWeatherGeneration = -1;
  DateTime? _lastWeatherAt;

  @override
  Stream<WatchProtocolEvent> get events => _session.frames
      .map((frame) => parseEvent(frame: frame))
      .where((event) => event != null)
      .cast<WatchProtocolEvent>();

  static WatchProtocolEvent? parseEvent({required MoYoungFrame frame}) {
    if (frame.isReply(
      to: MoYoungCommands.phoneControl,
      prefix: const [MoYoungCommands.rejectCall],
    )) {
      return const WatchRejectCallRequested();
    }
    if (frame.command == MoYoungCommands.phoneControl &&
        frame.payload.isNotEmpty) {
      final key = _mediaKeys[frame.payload.first];
      return key == null ? null : WatchMediaKeyPressed(key);
    }
    if (frame.command == MoYoungCommands.camera) {
      return const WatchShutterPressed();
    }
    if (frame.command == MoYoungCommands.weatherRequest) {
      return const WatchWeatherRequested();
    }
    if (frame.command == MoYoungCommands.callerName &&
        frame.payload.isNotEmpty) {
      return WatchCallerNameRequested(
        utf8.decode(frame.payload, allowMalformed: true),
      );
    }
    return null;
  }

  @override
  Future<void> sendNotification({
    required String packageName,
    required String appName,
    required String title,
    required String body,
    required bool isSmsApp,
  }) => _message(
    type: MoYoungMessageTypes.resolve(
      packageName: packageName,
      isSmsApp: isSmsApp,
      firmwareCode: _session.firmwareCode,
      supported: _session.supportedTypes,
    ),
    text: MoYoungText.cap(
      text: MoYoungText.sanitize(
        text: MoYoungText.compose(appName: appName, title: title, body: body),
      ),
      limit: _messageLimit,
    ),
  );

  @override
  Future<void> showIncomingCall({
    required String name,
    required String number,
  }) => _message(
    type: MoYoungMessageTypes.incomingCall,
    text: MoYoungText.cap(
      text: _caller(preferred: name, fallback: number),
      limit: MoYoungText.callLimit,
    ),
  );

  @override
  Future<void> sendCallerName({required String name}) => _message(
    type: MoYoungMessageTypes.incomingCall,
    text: MoYoungText.cutUtf8(
      text: MoYoungText.sanitize(text: name),
      maxBytes: callerNameLimit,
    ),
  );

  @override
  Future<void> sendMissedCall({required String caller}) => _message(
    type: MoYoungMessageTypes.missedCall,
    text: MoYoungText.cap(
      text: _caller(preferred: caller, fallback: ''),
      limit: _messageLimit,
    ),
  );

  @override
  Future<void> endCall() =>
      _message(type: MoYoungCommands.stopRinging, text: '');

  @override
  Future<void> sendWeather({
    required WatchWeather weather,
    required bool fahrenheit,
  }) async {
    _session.requireReady();
    if (weather.city.trim().isEmpty) {
      throw const ValidationException(debugMessage: 'Weather has no city');
    }
    final writes = MoYoungWeather.encode(
      weather: weather,
      fahrenheit: fahrenheit,
    );
    final fingerprint = writes
        .map((write) => '${write.command}:${write.payload}')
        .join('|');
    final turn = _weatherTail.then((_) async {
      final generation = _session.connectionGeneration;
      final lastAt = _lastWeatherAt;
      if (fingerprint == _lastWeather &&
          generation == _lastWeatherGeneration &&
          lastAt != null &&
          DateTime.now().difference(lastAt) < weatherCooldown) {
        return;
      }
      for (final write in writes) {
        await _session.send(command: write.command, payload: write.payload);
      }
      _lastWeather = fingerprint;
      _lastWeatherGeneration = generation;
      _lastWeatherAt = DateTime.now();
    });
    _weatherTail = turn.then<void>((_) {}, onError: (Object _) {});
    await turn;
  }

  @override
  Future<void> setCameraView({required bool open}) async {
    _session.requireReady();
    await _session.send(
      command: open ? MoYoungCommands.camera : 0x53,
      payload: open ? const [] : const [0x0e],
    );
  }

  int get _messageLimit => min(
    MoYoungText.messageLimit(watchMaxLength: _session.maxMessageLength),
    _maxTextBytes,
  );

  String _caller({required String preferred, required String fallback}) {
    final caller = preferred.isNotEmpty
        ? preferred
        : fallback.isNotEmpty
        ? fallback
        : MoYoungText.unknownCaller;
    return MoYoungText.sanitize(text: caller);
  }

  Future<void> _message({required int type, required String text}) async {
    _session.requireReady();
    await _session.send(
      command: MoYoungCommands.message,
      payload: [type, ...utf8.encode(text)],
    );
  }
}
