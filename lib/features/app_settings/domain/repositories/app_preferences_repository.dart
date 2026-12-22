import '../../../../core/error/typedef.dart';
import '../entities/app_preferences.dart';

abstract interface class IAppPreferencesRepository {
  AppPreferences read();

  ResultFuture<void> setLocaleTag({required String localeTag});

  ResultFuture<void> setSeedColor({required int argb});

  ResultFuture<void> setHasOnboarded({required bool value});

  ResultFuture<void> setSoundOn({required bool value});
}
