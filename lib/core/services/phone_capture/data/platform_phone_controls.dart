import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../../error/app_exception.dart';
import '../../watch_link/domain/enums/watch_media_key.dart';
import '../domain/phone_controls.dart';
import 'phone_capture_channels.dart';

@LazySingleton(as: IPhoneControls)
class PlatformPhoneControls implements IPhoneControls {
  const PlatformPhoneControls();

  @override
  Future<void> pressMediaKey({required WatchMediaKey key}) =>
      _invoke(method: 'mediaKey', argument: key.name);

  @override
  Future<void> savePhoto({required String path}) =>
      _invoke(method: 'savePhoto', argument: path);

  Future<void> _invoke({
    required String method,
    required String argument,
  }) async {
    try {
      await PhoneCaptureChannels.methods.invokeMethod<void>(method, argument);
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
