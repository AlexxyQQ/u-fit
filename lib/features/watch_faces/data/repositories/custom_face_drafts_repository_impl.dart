import 'package:injectable/injectable.dart';

import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/session/session_scope.dart';
import '../../../../core/storage/key_value_stores.dart';
import '../../domain/repositories/custom_face_drafts_repository.dart';

@LazySingleton(as: ICustomFaceDraftsRepository)
class CustomFaceDraftsRepositoryImpl implements ICustomFaceDraftsRepository {
  const CustomFaceDraftsRepositoryImpl({required IPreferencesStore store})
    : _store = store;
  static const _key = '${SessionScope.keyPrefix}watch_faces.custom_drafts';
  final IPreferencesStore _store;
  @override
  ResultFuture<String?> load() =>
      guard(() async => _store.getString(key: _key));
  @override
  ResultFuture<void> save({required String json}) =>
      guard(() => _store.setString(key: _key, value: json));
}
