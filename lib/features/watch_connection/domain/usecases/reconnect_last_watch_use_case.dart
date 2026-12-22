import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_connection_repository.dart';

@lazySingleton
class ReconnectLastWatchUseCase {
  const ReconnectLastWatchUseCase({
    required IWatchConnectionRepository repository,
  }) : _repository = repository;

  final IWatchConnectionRepository _repository;

  ResultFuture<void> call() => _repository.reconnectLast();
}
