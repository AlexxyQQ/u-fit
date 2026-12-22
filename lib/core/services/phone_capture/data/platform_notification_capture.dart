import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../../error/app_exception.dart';
import '../domain/entities/captured_notification.dart';
import '../domain/notification_capture.dart';
import 'phone_capture_channels.dart';

@LazySingleton(as: INotificationCapture)
class PlatformNotificationCapture implements INotificationCapture {
  PlatformNotificationCapture();

  @override
  late final Stream<CapturedNotification> notifications = PhoneCaptureChannels
      .notifications
      .receiveBroadcastStream()
      .map((event) => parse(event: event))
      .where((notification) => notification != null)
      .cast<CapturedNotification>();

  static CapturedNotification? parse({required Object? event}) {
    if (event is! Map) {
      return null;
    }
    final packageName = event['packageName'];
    final postTime = event['postTime'];
    if (packageName is! String || postTime is! int) {
      return null;
    }
    final appName = event['appName'];
    final title = event['title'];
    final text = event['text'];
    return CapturedNotification(
      packageName: packageName,
      appName: appName is String && appName.isNotEmpty ? appName : packageName,
      title: title is String ? title : '',
      text: text is String ? text : '',
      postedAt: DateTime.fromMillisecondsSinceEpoch(postTime),
      isSmsApp: event['isSmsApp'] == true,
    );
  }

  @override
  Future<bool> hasAccess() async =>
      await _invoke<bool>('hasNotificationAccess') ?? false;

  @override
  Future<void> openAccessSettings() =>
      _invoke<void>('openNotificationAccessSettings');

  Future<T?> _invoke<T>(String method) async {
    try {
      return await PhoneCaptureChannels.methods.invokeMethod<T>(method);
    } on PlatformException catch (e, s) {
      Error.throwWithStackTrace(
        UnknownException(debugMessage: '$method failed', cause: e),
        s,
      );
    } on MissingPluginException catch (e, s) {
      Error.throwWithStackTrace(
        UnknownException(debugMessage: '$method is Android only', cause: e),
        s,
      );
    }
  }
}
