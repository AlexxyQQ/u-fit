import 'package:injectable/injectable.dart';

import '../repositories/watch_test_repository.dart';

@lazySingleton
class ClearWatchLogUseCase {
  const ClearWatchLogUseCase({required IWatchTestRepository repository})
    : _repository = repository;

  final IWatchTestRepository _repository;

  void call() => _repository.clearLog();
}
