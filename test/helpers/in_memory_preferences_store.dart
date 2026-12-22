import 'dart:async';

import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/core/storage/key_value_stores.dart';

class InMemoryPreferencesStore implements IPreferencesStore {
  InMemoryPreferencesStore({this.writeDelay = Duration.zero});

  final Duration writeDelay;
  final Map<String, Object> values = {};
  bool failWrites = false;
  String? failOn;

  Future<void> _write(void Function() body, {String? key}) async {
    if (writeDelay != Duration.zero) {
      await Future<void>.delayed(writeDelay);
    }
    if (failWrites || (key != null && key == failOn)) {
      throw const StorageException(debugMessage: 'write failed');
    }
    body();
  }

  @override
  Set<String> keys() => values.keys.toSet();

  @override
  String? getString({required String key}) {
    final value = values[key];
    return value is String ? value : null;
  }

  @override
  Future<void> setString({required String key, required String value}) =>
      _write(() => values[key] = value, key: key);

  @override
  bool? getBool({required String key}) {
    final value = values[key];
    return value is bool ? value : null;
  }

  @override
  Future<void> setBool({required String key, required bool value}) =>
      _write(() => values[key] = value, key: key);

  @override
  Future<void> remove({required String key}) =>
      _write(() => values.remove(key), key: key);

  @override
  Future<void> removeByPrefix({required String prefix}) =>
      _write(() => values.removeWhere((key, _) => key.startsWith(prefix)));

  @override
  Future<void> clear() => _write(values.clear);
}
