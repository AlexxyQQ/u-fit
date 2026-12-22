import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_photo_layout.dart';
import '../repositories/watch_faces_repository.dart';

@lazySingleton
class SetPhotoStyleUseCase {
  const SetPhotoStyleUseCase({required IWatchFacesRepository repository})
    : _repository = repository;

  final IWatchFacesRepository _repository;

  ResultFuture<WatchPhotoLayout> call({required WatchPhotoLayout layout}) =>
      _repository.setPhotoStyle(layout: layout);
}
