import '../../models/remembered_watch_model.dart';

abstract interface class IWatchLocalDataSource {
  RememberedWatchModel? read();

  Future<void> write({required RememberedWatchModel watch});

  Future<void> clear();
}
