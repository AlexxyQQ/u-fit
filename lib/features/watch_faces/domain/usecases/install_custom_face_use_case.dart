import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../repositories/watch_faces_repository.dart';

@lazySingleton
class InstallCustomFaceUseCase {
  const InstallCustomFaceUseCase({required IWatchFacesRepository repository})
    : _repository = repository;

  final IWatchFacesRepository _repository;

  Stream<Either<Failure, double>> call({
    required Uint8List bytes,
    required int faceId,
  }) => _repository.installCustomFace(bytes: bytes, faceId: faceId);
}
