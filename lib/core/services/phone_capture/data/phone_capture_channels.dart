import 'package:flutter/services.dart';

abstract final class PhoneCaptureChannels {
  static const MethodChannel methods = MethodChannel('ultima_companion/phone');
  static const EventChannel notifications = EventChannel(
    'ultima_companion/notifications',
  );
  static const EventChannel calls = EventChannel('ultima_companion/calls');
}
