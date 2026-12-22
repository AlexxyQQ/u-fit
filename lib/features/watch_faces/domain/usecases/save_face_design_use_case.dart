import 'dart:typed_data';

import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/face_design.dart';
import '../repositories/companion_face_slots_repository.dart';

@lazySingleton
class SaveFaceDesignUseCase {
  const SaveFaceDesignUseCase({
    required ICompanionFaceSlotsRepository repository,
  }) : _repository = repository;

  final ICompanionFaceSlotsRepository _repository;

  ResultFuture<void> call({
    required int slot,
    required FaceDesign design,
    required Uint8List bytes,
    required int faceId,
  }) => _repository.saveDesign(
    slot: slot,
    design: design,
    bytes: bytes,
    faceId: faceId,
  );
}
