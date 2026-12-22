import 'dart:typed_data';

import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/companion_face_slots_repository.dart';

@lazySingleton
class SaveCompanionFaceSlotUseCase {
  const SaveCompanionFaceSlotUseCase({
    required ICompanionFaceSlotsRepository repository,
  }) : _repository = repository;
  final ICompanionFaceSlotsRepository _repository;
  ResultFuture<void> call({
    required int slot,
    required String name,
    required Uint8List bytes,
    required int faceId,
  }) => _repository.save(slot: slot, name: name, bytes: bytes, faceId: faceId);
}
