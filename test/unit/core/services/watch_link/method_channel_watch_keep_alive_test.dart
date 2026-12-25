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

  test('has nothing to ask on iOS, so it never nags', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

    expect(await keepAlive.isUnrestricted(), isTrue);
    await expectLater(keepAlive.requestUnrestricted(), completes);
  });

  test('asks Android whether battery saving may stop the app', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MethodChannelWatchKeepAlive.channel, (
          call,
        ) async {
          calls.add(call.method);
          return call.method == 'isUnrestricted' ? false : null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannelWatchKeepAlive.channel, null),
    );

    expect(await keepAlive.isUnrestricted(), isFalse);
    await keepAlive.requestUnrestricted();

    expect(calls, ['isUnrestricted', 'requestUnrestricted']);
  });
}
