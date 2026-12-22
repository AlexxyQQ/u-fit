import 'dart:io';

import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/error/app_exception.dart';
import '../../../../health/domain/entities/health_day.dart';
import '../../helpers/health_day_payload_encoder.dart';

@lazySingleton
class HealthConnectDataSource {
  HealthConnectDataSource({
    @ignoreParam MethodChannel? channel,
    @ignoreParam bool Function()? isAndroidPlatform,
  }) : _channel = channel ?? const MethodChannel(channelName),
       _isAndroidPlatform = isAndroidPlatform ?? _defaultIsAndroid;

  static const String channelName = 'ultima_companion/health_sync';

  final MethodChannel _channel;
  final bool Function() _isAndroidPlatform;

  Future<bool> isAvailable() async {
    if (!_isAndroidPlatform()) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>(
        'isHealthConnectAvailable',
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> connect() async {
    if (!_isAndroidPlatform()) {
      throw const PermissionException(
        debugMessage: 'health_connect_android_only',
      );
    }
    try {
      final granted = await _channel.invokeMethod<bool>('connectHealthConnect');
      return granted ?? false;
    } on PlatformException catch (error) {
      throw PermissionException(
        debugMessage: error.message ?? error.code,
        cause: error,
      );
    } on MissingPluginException catch (error) {
      throw PermissionException(
        debugMessage: 'health_connect_plugin_missing',
        cause: error,
      );
    }
  }

  Future<int> sync({required List<HealthDay> days}) async {
    if (!_isAndroidPlatform()) {
      throw const PermissionException(
        debugMessage: 'health_connect_android_only',
      );
    }
    final payload = HealthDayPayloadEncoder.encodeDays(days: days);
    if (payload.isEmpty) {
      return 0;
    }
    try {
      final count = await _channel.invokeMethod<int>('syncHealthConnect', {
        'days': payload,
      });
      return count ?? payload.length;
    } on PlatformException catch (error) {
      throw UnknownException(
        debugMessage: error.message ?? error.code,
        cause: error,
      );
    } on MissingPluginException catch (error) {
      throw PermissionException(
        debugMessage: 'health_connect_plugin_missing',
        cause: error,
      );
    }
  }

  Future<void> disconnect() async {
    if (!_isAndroidPlatform()) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('disconnectHealthConnect');
    } on MissingPluginException {
      return;
    } on PlatformException catch (error) {
      throw UnknownException(
        debugMessage: error.message ?? error.code,
        cause: error,
      );
    }
  }

  static bool _defaultIsAndroid() =>
      const bool.fromEnvironment('dart.library.io') && Platform.isAndroid;
}
