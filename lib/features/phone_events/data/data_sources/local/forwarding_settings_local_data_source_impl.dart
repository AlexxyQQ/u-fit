import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../../../../../core/storage/key_value_stores.dart';
import '../../../domain/entities/forwarding_settings.dart';
import 'forwarding_settings_local_data_source.dart';

@LazySingleton(as: IForwardingSettingsLocalDataSource)
class ForwardingSettingsLocalDataSourceImpl
    implements IForwardingSettingsLocalDataSource {
  const ForwardingSettingsLocalDataSourceImpl({
    required IPreferencesStore store,
  }) : _store = store;

  static const String notificationsKey = 'phone_events.forward_notifications';
  static const String callsKey = 'phone_events.forward_calls';

  static const String hideTextKey = 'phone_events.hide_message_text';
  static const String appsKey = 'phone_events.apps';
  static const String mutedAppsKey = 'phone_events.muted_apps';

  final IPreferencesStore _store;

  @override
  ForwardingSettings read() => ForwardingSettings(
    forwardNotifications: _store.getBool(key: notificationsKey) ?? true,
    forwardCalls: _store.getBool(key: callsKey) ?? true,
    hideMessageText: _store.getBool(key: hideTextKey) ?? false,
    apps: Map<String, String>.from(
      jsonDecode(_store.getString(key: appsKey) ?? '{}') as Map,
    ),
    mutedApps: Set<String>.from(
      jsonDecode(_store.getString(key: mutedAppsKey) ?? '[]') as List,
    ),
  );

  @override
  Future<void> write({required ForwardingSettings settings}) async {
    await _store.setBool(
      key: notificationsKey,
      value: settings.forwardNotifications,
    );
    await _store.setBool(key: callsKey, value: settings.forwardCalls);
    await _store.setBool(key: hideTextKey, value: settings.hideMessageText);
    await _store.setString(key: appsKey, value: jsonEncode(settings.apps));
    await _store.setString(
      key: mutedAppsKey,
      value: jsonEncode(settings.mutedApps.toList()),
    );
  }
}
