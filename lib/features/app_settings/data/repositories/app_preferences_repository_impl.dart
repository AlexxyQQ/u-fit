import 'package:injectable/injectable.dart';

import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/storage/key_value_stores.dart';
import '../../domain/entities/app_preferences.dart';
import '../../domain/repositories/app_preferences_repository.dart';

@LazySingleton(as: IAppPreferencesRepository)
class AppPreferencesRepositoryImpl implements IAppPreferencesRepository {
  AppPreferencesRepositoryImpl({required IPreferencesStore store})
    : _store = store;

  static const String localeKey = 'prefs.locale';
  static const String hasOnboardedKey = 'prefs.has_onboarded';
  static const String soundOnKey = 'prefs.sound_on';

  static const String seedColorKey = 'prefs.seed_color';

  final IPreferencesStore _store;

  @override
  AppPreferences read() {
    final localeTag = _store.getString(key: localeKey);
    final seedColor = _store.getString(key: seedColorKey);
    return AppPreferences(
      seedColor: seedColor == null ? null : int.tryParse(seedColor),
      localeTag: localeTag == null || localeTag.isEmpty ? null : localeTag,
      hasOnboarded: _store.getBool(key: hasOnboardedKey) ?? false,
      soundOn: _store.getBool(key: soundOnKey) ?? true,
    );
  }

  @override
  ResultFuture<void> setLocaleTag({required String localeTag}) =>
      guard(() => _store.setString(key: localeKey, value: localeTag));

  @override
  ResultFuture<void> setSeedColor({required int argb}) =>
      guard(() => _store.setString(key: seedColorKey, value: '$argb'));

  @override
  ResultFuture<void> setHasOnboarded({required bool value}) =>
      guard(() => _store.setBool(key: hasOnboardedKey, value: value));

  @override
  ResultFuture<void> setSoundOn({required bool value}) =>
      guard(() => _store.setBool(key: soundOnKey, value: value));
}
