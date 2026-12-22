import 'dart:io';

import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/error/app_exception.dart';
import '../../../../health/domain/entities/health_day.dart';
import '../../helpers/connected_apps_failure_mapper.dart';
import '../../helpers/health_day_payload_encoder.dart';

@lazySingleton
class AppleHealthDataSource {
  AppleHealthDataSource({
    @ignoreParam MethodChannel? channel,
    @ignoreParam bool Function()? isIosPlatform,
  }) : _channel = channel ?? const MethodChannel(channelName),
       _isIosPlatform = isIosPlatform ?? _defaultIsIos;

  static const String channelName = 'ultima_companion/health_sync';

  final MethodChannel _channel;
  final bool Function() _isIosPlatform;

  Future<bool> isAvailable() async {
    if (!_isIosPlatform()) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>(
        'isAppleHealthAvailable',
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> connect() async {
    if (!_isIosPlatform()) {
      throw const ValidationException(
        statusCode: ConnectedAppsFailureMapper.appleHealthUnavailable,
        debugMessage: 'apple_health_ios_only',
      );
    }
    try {
      final granted = await _channel.invokeMethod<bool>('connectAppleHealth');
      return granted ?? false;
    } on PlatformException catch (error) {
      throw _mapPlatformException(error: error);
    } on MissingPluginException catch (error) {
      throw ValidationException(
        statusCode: ConnectedAppsFailureMapper.appleHealthUnavailable,
        debugMessage: 'apple_health_plugin_missing',
        cause: error,
      );
    }
  }

  Future<int> sync({required List<HealthDay> days}) async {
    if (!_isIosPlatform()) {
      throw const ValidationException(
        statusCode: ConnectedAppsFailureMapper.appleHealthUnavailable,
        debugMessage: 'apple_health_ios_only',
      );
    }
    final payload = HealthDayPayloadEncoder.encodeDays(days: days);
    if (payload.isEmpty) {
      return 0;
    }
    try {
      final count = await _channel.invokeMethod<int>('syncAppleHealth', {
        'days': payload,
      });
      return count ?? payload.length;
    } on PlatformException catch (error) {
      throw _mapPlatformException(error: error);
    } on MissingPluginException catch (error) {
      throw ValidationException(
        statusCode: ConnectedAppsFailureMapper.appleHealthUnavailable,
        debugMessage: 'apple_health_plugin_missing',
        cause: error,
      );
    }
  }

  AppException _mapPlatformException({required PlatformException error}) {
    final message = (error.message ?? '').toLowerCase();
    if (error.code == 'healthkit_entitlement' ||
        message.contains('entitlement') ||
        message.contains('com.apple.developer.healthkit')) {
      return ValidationException(
        statusCode: ConnectedAppsFailureMapper.appleHealthEntitlement,
        debugMessage: error.message ?? error.code,
        cause: error,
      );
    }
    if (error.code == 'unavailable') {
      return ValidationException(
        statusCode: ConnectedAppsFailureMapper.appleHealthUnavailable,
        debugMessage: error.message ?? error.code,
        cause: error,
      );
    }
    return PermissionException(
      debugMessage: error.message ?? error.code,
      cause: error,
    );
  }

  Future<void> disconnect() async {
    if (!_isIosPlatform()) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('disconnectAppleHealth');
    } on MissingPluginException {
      return;
    } on PlatformException catch (error) {
      throw UnknownException(
        debugMessage: error.message ?? error.code,
        cause: error,
      );
    }
  }

  static bool _defaultIsIos() =>
      const bool.fromEnvironment('dart.library.io') && Platform.isIOS;
}
