import 'dart:typed_data';

import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_faces_repository.dart';

@lazySingleton
class PickFaceDesignPhotoUseCase {
  const PickFaceDesignPhotoUseCase({required IWatchFacesRepository repository})
    : _repository = repository;

  final IWatchFacesRepository _repository;

  ResultFuture<Uint8List?> call() => _repository.pickDesignPhoto();
}
