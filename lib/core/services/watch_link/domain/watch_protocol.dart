import 'entities/watch_protocol_event.dart';
import 'entities/watch_weather.dart';

abstract interface class IWatchProtocol {
  Stream<WatchProtocolEvent> get events;

  Future<void> sendNotification({
    required String packageName,
    required String appName,
    required String title,
    required String body,
    required bool isSmsApp,
  });

  Future<void> showIncomingCall({required String name, required String number});

  Future<void> sendCallerName({required String name});

  Future<void> sendMissedCall({required String caller});

  Future<void> endCall();

  Future<void> sendWeather({
    required WatchWeather weather,
    required bool fahrenheit,
  });

  /// Shows or hides the shutter button on the watch.
  Future<void> setCameraView({required bool open});
}
