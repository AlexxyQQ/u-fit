import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/phone_capture/data/platform_call_monitor.dart';
import 'package:ultima_companion/core/services/phone_capture/data/platform_notification_capture.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/entities/captured_notification.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/entities/phone_call.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/enums/call_state.dart';

void main() {
  group('notification payload', () {
    test('maps every field', () {
      final parsed = PlatformNotificationCapture.parse(
        event: <Object?, Object?>{
          'packageName': 'com.whatsapp',
          'appName': 'WhatsApp',
          'title': 'Sam',
          'text': 'Hi',
          'postTime': 1000,
        },
      );

      expect(
        parsed,
        CapturedNotification(
          packageName: 'com.whatsapp',
          appName: 'WhatsApp',
          title: 'Sam',
          text: 'Hi',
          postedAt: DateTime.fromMillisecondsSinceEpoch(1000),
        ),
      );
    });

    test('drops a payload without a package or time', () {
      expect(PlatformNotificationCapture.parse(event: 'nope'), isNull);
      expect(
        PlatformNotificationCapture.parse(event: {'packageName': 'a'}),
        isNull,
      );
    });
  });

  group('call payload', () {
    final now = DateTime(2026);

    test('treats empty values as absent', () {
      expect(
        PlatformCallMonitor.parse(
          event: {'state': 'ringing', 'number': '', 'contactName': null},
          now: now,
        ),
        PhoneCall(state: CallState.ringing, at: now),
      );
    });

    test('drops an unknown state', () {
      expect(
        PlatformCallMonitor.parse(event: {'state': 'busy'}, now: now),
        isNull,
      );
    });
  });
}
