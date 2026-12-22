import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/camera_remote_repository.dart';

@lazySingleton
class SavePhotoUseCase {
  const SavePhotoUseCase({required ICameraRemoteRepository repository})
    : _repository = repository;

  final ICameraRemoteRepository _repository;

  ResultFuture<void> call({required String path}) =>
      _repository.savePhoto(path: path);
}
