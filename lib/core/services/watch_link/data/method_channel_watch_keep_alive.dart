import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../../error/app_exception.dart';
import '../domain/watch_keep_alive.dart';

@LazySingleton(as: IWatchKeepAlive)
class MethodChannelWatchKeepAlive implements IWatchKeepAlive {
  const MethodChannelWatchKeepAlive();

  static const MethodChannel channel = MethodChannel(
    'ultima_companion/keep_alive',
  );

  @override
  Future<void> start() => _invoke<void>('start');

  @override
  Future<void> stop() => _invoke<void>('stop');

  @override
  Future<bool> isUnrestricted() async =>
      defaultTargetPlatform != TargetPlatform.android ||
      await _invoke<bool>('isUnrestricted') == true;

  @override
  Future<void> requestUnrestricted() => _invoke<void>('requestUnrestricted');

  Future<T?> _invoke<T>(String method) async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    try {
      return await channel.invokeMethod<T>(method);
    } on PlatformException catch (e, s) {
      Error.throwWithStackTrace(
        UnknownException(debugMessage: 'keep_alive.$method failed', cause: e),
        s,
      );
    } on MissingPluginException catch (e, s) {
      Error.throwWithStackTrace(
        UnknownException(debugMessage: 'keep_alive is Android only', cause: e),
        s,
      );
    }
  }
}
