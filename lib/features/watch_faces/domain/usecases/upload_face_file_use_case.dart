import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../entities/picked_face_file.dart';
import '../repositories/watch_faces_repository.dart';

@lazySingleton
class UploadFaceFileUseCase {
  const UploadFaceFileUseCase({required IWatchFacesRepository repository})
    : _repository = repository;

  final IWatchFacesRepository _repository;

  Stream<Either<Failure, double>> call({required PickedFaceFile file}) =>
      _repository.uploadFaceFile(file: file);
}
