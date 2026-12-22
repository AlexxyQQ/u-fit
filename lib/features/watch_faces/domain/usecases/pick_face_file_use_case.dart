import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/picked_face_file.dart';
import '../repositories/watch_faces_repository.dart';

@lazySingleton
class PickFaceFileUseCase {
  const PickFaceFileUseCase({required IWatchFacesRepository repository})
    : _repository = repository;

  final IWatchFacesRepository _repository;

  ResultFuture<PickedFaceFile?> call() => _repository.pickFaceFile();
}
