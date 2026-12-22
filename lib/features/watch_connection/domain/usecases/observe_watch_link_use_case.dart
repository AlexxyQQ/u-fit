import 'package:injectable/injectable.dart';

import '../../../../core/services/watch_link/domain/entities/watch_link_state.dart';
import '../repositories/watch_connection_repository.dart';

@lazySingleton
class ObserveWatchLinkUseCase {
  const ObserveWatchLinkUseCase({
    required IWatchConnectionRepository repository,
  }) : _repository = repository;

  final IWatchConnectionRepository _repository;

  Stream<WatchLinkState> call() => _repository.linkStates;
}
