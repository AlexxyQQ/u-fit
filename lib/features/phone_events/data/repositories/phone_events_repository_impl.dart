import 'package:injectable/injectable.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/services/phone_capture/domain/call_monitor.dart';
import '../../../../core/services/phone_capture/domain/entities/captured_notification.dart';
import '../../../../core/services/phone_capture/domain/entities/phone_call.dart';
import '../../../../core/services/phone_capture/domain/notification_capture.dart';
import '../../../../core/services/phone_capture/domain/phone_controls.dart';
import '../../../../core/services/watch_link/domain/entities/watch_protocol_event.dart';
import '../../../../core/services/watch_link/domain/enums/watch_media_key.dart';
import '../../../../core/services/watch_link/domain/watch_protocol.dart';
import '../../../../core/services/watch_link/domain/watch_session.dart';
import '../../domain/entities/forwarding_settings.dart';
import '../../domain/repositories/phone_events_repository.dart';
import '../data_sources/local/forwarding_settings_local_data_source.dart';

@LazySingleton(as: IPhoneEventsRepository)
class PhoneEventsRepositoryImpl implements IPhoneEventsRepository {
  const PhoneEventsRepositoryImpl({
    required INotificationCapture notificationCapture,
    required ICallMonitor callMonitor,
    required IWatchSession session,
    required IWatchProtocol protocol,
    required IForwardingSettingsLocalDataSource local,
    required IPhoneControls controls,
  }) : _notificationCapture = notificationCapture,
       _callMonitor = callMonitor,
       _session = session,
       _protocol = protocol,
       _local = local,
       _controls = controls;

  final INotificationCapture _notificationCapture;
  final ICallMonitor _callMonitor;
  final IWatchSession _session;
  final IWatchProtocol _protocol;
  final IForwardingSettingsLocalDataSource _local;
  final IPhoneControls _controls;

  @override
  Stream<CapturedNotification> get notifications =>
      _notificationCapture.notifications;

  @override
  Stream<PhoneCall> get calls => _callMonitor.calls;

  @override
  Stream<WatchProtocolEvent> get watchEvents => _protocol.events;

  @override
  bool get isWatchConnected => _session.state.phase.isReady;

  @override
  ForwardingSettings readSettings() => _local.read();

  @override
  ResultFuture<void> saveSettings({required ForwardingSettings settings}) =>
      guard(() => _local.write(settings: settings));

  @override
  ResultFuture<void> sendNotification({
    required CapturedNotification notification,
    required String title,
    required String body,
  }) => guard(
    () => _protocol.sendNotification(
      packageName: notification.packageName,
      appName: notification.appName,
      title: title,
      body: body,
      isSmsApp: notification.isSmsApp,
    ),
  );

  @override
  ResultFuture<void> showIncomingCall({
    required String name,
    required String number,
  }) => guard(() => _protocol.showIncomingCall(name: name, number: number));

  @override
  ResultFuture<void> dismissWatchCall() => guard(_protocol.endCall);

  @override
  ResultFuture<void> sendMissedCall({required String caller}) =>
      guard(() => _protocol.sendMissedCall(caller: caller));

  @override
  ResultFuture<void> answerCallerName({required String number}) =>
      guard(() async {
        final name = await _callMonitor.lookupContact(number: number);
        await _protocol.sendCallerName(name: name ?? number);
      });

  @override
  ResultFuture<void> endPhoneCall() => guard(() async {
    if (!await _callMonitor.endCall()) {
      throw const PermissionException(debugMessage: 'Call was not ended');
    }
  });

  @override
  ResultFuture<void> pressMediaKey({required WatchMediaKey key}) =>
      guard(() => _controls.pressMediaKey(key: key));

  @override
  ResultFuture<bool> hasNotificationAccess() =>
      guard(_notificationCapture.hasAccess);

  @override
  ResultFuture<void> openNotificationAccessSettings() =>
      guard(_notificationCapture.openAccessSettings);
}
