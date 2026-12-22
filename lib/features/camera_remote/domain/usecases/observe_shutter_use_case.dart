import 'package:injectable/injectable.dart';

import '../repositories/camera_remote_repository.dart';

@lazySingleton
class ObserveShutterUseCase {
  const ObserveShutterUseCase({required ICameraRemoteRepository repository})
    : _repository = repository;

  final ICameraRemoteRepository _repository;

  Stream<void> call() => _repository.shutterPresses;
}
