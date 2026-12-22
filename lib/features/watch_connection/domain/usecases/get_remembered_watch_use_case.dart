import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/remembered_watch.dart';
import '../repositories/watch_connection_repository.dart';

@lazySingleton
class GetRememberedWatchUseCase {
  const GetRememberedWatchUseCase({
    required IWatchConnectionRepository repository,
  }) : _repository = repository;

  final IWatchConnectionRepository _repository;

  ResultFuture<RememberedWatch?> call() => _repository.remembered();
}
