import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/camera_remote_repository.dart';

@lazySingleton
class SetWatchCameraViewUseCase {
  const SetWatchCameraViewUseCase({required ICameraRemoteRepository repository})
    : _repository = repository;

  final ICameraRemoteRepository _repository;

  ResultFuture<void> call({required bool open}) =>
      _repository.setWatchView(open: open);
}
