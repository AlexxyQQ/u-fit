import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_preferences.freezed.dart';

@freezed
abstract class AppPreferences with _$AppPreferences {
  const factory AppPreferences({
    String? localeTag,
    int? seedColor,
    @Default(false) bool hasOnboarded,
    @Default(true) bool soundOn,
  }) = _AppPreferences;
}
