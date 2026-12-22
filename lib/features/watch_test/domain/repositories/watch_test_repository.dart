import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_log_entry.dart';

abstract interface class IWatchTestRepository {
  Stream<List<WatchLogEntry>> get logEntries;

  void clearLog();

  ResultFuture<void> sendRawFrame({required String hex});
}
