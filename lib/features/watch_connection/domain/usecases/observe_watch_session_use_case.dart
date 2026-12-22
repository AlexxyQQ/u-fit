import 'package:injectable/injectable.dart';

import '../../../../core/services/watch_link/domain/entities/watch_session_state.dart';
import '../repositories/watch_connection_repository.dart';

@lazySingleton
class ObserveWatchSessionUseCase {
  const ObserveWatchSessionUseCase({
    required IWatchConnectionRepository repository,
  }) : _repository = repository;

  final IWatchConnectionRepository _repository;

  Stream<WatchSessionState> call() => _repository.sessionStates;
}
