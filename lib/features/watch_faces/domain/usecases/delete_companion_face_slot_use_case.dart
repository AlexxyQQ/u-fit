import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/companion_face_slots_repository.dart';

@lazySingleton
class DeleteCompanionFaceSlotUseCase {
  const DeleteCompanionFaceSlotUseCase({
    required ICompanionFaceSlotsRepository repository,
  }) : _repository = repository;

  final ICompanionFaceSlotsRepository _repository;

  ResultFuture<void> call({required int slot}) =>
      _repository.delete(slot: slot);
}
