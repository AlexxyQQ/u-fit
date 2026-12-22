import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_faces_repository.dart';

@lazySingleton
class CancelFaceUploadUseCase {
  const CancelFaceUploadUseCase({required IWatchFacesRepository repository})
    : _repository = repository;

  final IWatchFacesRepository _repository;

  ResultFuture<void> call() => _repository.cancelUpload();
}
