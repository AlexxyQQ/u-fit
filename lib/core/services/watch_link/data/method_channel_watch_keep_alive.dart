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
  Future<void> start() => _invoke('start');

  @override
  Future<void> stop() => _invoke('stop');

  Future<void> _invoke(String method) async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    try {
      await channel.invokeMethod<void>(method);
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
