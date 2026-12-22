import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/companion_face_slot.dart';
import '../repositories/companion_face_slots_repository.dart';

@lazySingleton
class LoadCompanionFaceSlotsUseCase {
  const LoadCompanionFaceSlotsUseCase({
    required ICompanionFaceSlotsRepository repository,
  }) : _repository = repository;
  final ICompanionFaceSlotsRepository _repository;
  ResultFuture<List<CompanionFaceSlot>> call() => _repository.load();
}
