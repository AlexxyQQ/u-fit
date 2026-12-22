import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_faces_repository.dart';

@lazySingleton
class SelectWatchFaceUseCase {
  const SelectWatchFaceUseCase({required IWatchFacesRepository repository})
    : _repository = repository;

  final IWatchFacesRepository _repository;

  ResultFuture<int> call({required int slot}) =>
      _repository.selectSlot(slot: slot);
}
