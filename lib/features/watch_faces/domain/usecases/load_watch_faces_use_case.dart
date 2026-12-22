import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/watch_face_overview.dart';
import '../repositories/watch_faces_repository.dart';

@lazySingleton
class LoadWatchFacesUseCase {
  const LoadWatchFacesUseCase({required IWatchFacesRepository repository})
    : _repository = repository;

  final IWatchFacesRepository _repository;

  ResultFuture<WatchFaceOverview> call() => _repository.loadOverview();
}
