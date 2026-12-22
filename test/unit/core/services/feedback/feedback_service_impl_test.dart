import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/feedback/data/feedback_service_impl.dart';
import 'package:ultima_companion/core/services/feedback/domain/enums/feedback_cue.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Object?> haptics;

  setUp(() {
    haptics = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }
          return null;
        });
  });

  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null),
  );

  test('each cue has its own haptic, and the scan click has none', () async {
    final service = FeedbackServiceImpl();

    for (final cue in FeedbackCue.values) {
      await service.play(cue: cue, sound: false);
    }

    expect(haptics, [
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.mediumImpact',
    ]);
  });

  test('iOS uses the ambient category, which mixes and respects mute', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final context = FeedbackServiceImpl.audioContext();

    expect(context.iOS.category, AVAudioSessionCategory.ambient);
    expect(context.iOS.options, isEmpty);
  });
}
