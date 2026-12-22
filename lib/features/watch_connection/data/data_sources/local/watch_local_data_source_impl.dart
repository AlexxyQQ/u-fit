import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../../../../../core/error/app_exception.dart';
import '../../../../../core/storage/key_value_stores.dart';
import '../../models/remembered_watch_model.dart';
import 'watch_local_data_source.dart';

@LazySingleton(as: IWatchLocalDataSource)
class WatchLocalDataSourceImpl implements IWatchLocalDataSource {
  const WatchLocalDataSourceImpl({required IPreferencesStore store})
    : _store = store;

  static const String key = 'watch.remembered';

  final IPreferencesStore _store;

  @override
  RememberedWatchModel? read() {
    final raw = _store.getString(key: key);
    if (raw == null) {
      return null;
    }
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException catch (e, s) {
      Error.throwWithStackTrace(ParseException(cause: e), s);
    }
    if (json is! Map<String, dynamic> || json['id'] is! String) {
      throw const ParseException(debugMessage: 'Stored watch is malformed');
    }
    return RememberedWatchModel.fromJson(json);
  }

  @override
  Future<void> write({required RememberedWatchModel watch}) =>
      _store.setString(key: key, value: jsonEncode(watch.toJson()));

  @override
  Future<void> clear() => _store.remove(key: key);
}
