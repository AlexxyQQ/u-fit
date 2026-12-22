import '../../../../core/error/typedef.dart';

abstract interface class ICustomFaceDraftsRepository {
  ResultFuture<String?> load();
  ResultFuture<void> save({required String json});
}
