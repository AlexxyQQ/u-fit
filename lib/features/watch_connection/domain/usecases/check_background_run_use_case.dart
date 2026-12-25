import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_connection_repository.dart';

@lazySingleton
class CheckBackgroundRunUseCase {
  const CheckBackgroundRunUseCase({
    required IWatchConnectionRepository repository,
  }) : _repository = repository;

  final IWatchConnectionRepository _repository;

  ResultFuture<bool> call() => _repository.backgroundUnrestricted();
}
