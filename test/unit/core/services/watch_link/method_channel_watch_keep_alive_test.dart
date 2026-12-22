import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/core/services/watch_link/data/method_channel_watch_keep_alive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const keepAlive = MethodChannelWatchKeepAlive();

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('does nothing on iOS, so connecting does not fail', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

    await expectLater(keepAlive.start(), completes);
    await expectLater(keepAlive.stop(), completes);
  });

  test('still reports a missing service on Android', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;

    await expectLater(keepAlive.start(), throwsA(isA<UnknownException>()));
  });
}
