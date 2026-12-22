import 'package:injectable/injectable.dart';

import '../../../../core/services/watch_link/domain/entities/watch_log_entry.dart';
import '../repositories/watch_test_repository.dart';

@lazySingleton
class ObserveWatchLogUseCase {
  const ObserveWatchLogUseCase({required IWatchTestRepository repository})
    : _repository = repository;

  final IWatchTestRepository _repository;

  Stream<List<WatchLogEntry>> call() => _repository.logEntries;
}
