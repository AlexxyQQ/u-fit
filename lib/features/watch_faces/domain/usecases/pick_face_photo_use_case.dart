import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_photo_layout.dart';
import '../entities/prepared_photo.dart';
import '../repositories/watch_faces_repository.dart';

@lazySingleton
class PickFacePhotoUseCase {
  const PickFacePhotoUseCase({required IWatchFacesRepository repository})
    : _repository = repository;

  final IWatchFacesRepository _repository;

  ResultFuture<PreparedPhoto?> call({required WatchPhotoLayout layout}) =>
      _repository.pickPhoto(layout: layout);
}
