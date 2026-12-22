import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/services/watch_link/domain/entities/watch_photo_layout.dart';
import '../entities/prepared_photo.dart';
import '../repositories/watch_faces_repository.dart';

@lazySingleton
class UploadPhotoFaceUseCase {
  const UploadPhotoFaceUseCase({required IWatchFacesRepository repository})
    : _repository = repository;

  final IWatchFacesRepository _repository;

  Stream<Either<Failure, double>> call({
    required WatchPhotoLayout layout,
    required PreparedPhoto photo,
  }) => _repository.uploadPhotoFace(layout: layout, photo: photo);
}
