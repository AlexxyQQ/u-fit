import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_connection_repository.dart';

@lazySingleton
class ConnectWatchUseCase {
  const ConnectWatchUseCase({required IWatchConnectionRepository repository})
    : _repository = repository;

  final IWatchConnectionRepository _repository;

  ResultFuture<void> call({required String id, required String name}) =>
      _repository.connect(id: id, name: name);
}
