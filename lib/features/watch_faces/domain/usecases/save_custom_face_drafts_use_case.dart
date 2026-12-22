import 'package:injectable/injectable.dart';
import '../../../../core/error/typedef.dart';
import '../repositories/custom_face_drafts_repository.dart';

@lazySingleton
class SaveCustomFaceDraftsUseCase {
  const SaveCustomFaceDraftsUseCase({
    required ICustomFaceDraftsRepository repository,
  }) : _repository = repository;
  final ICustomFaceDraftsRepository _repository;
  ResultFuture<void> call({required String json}) =>
      _repository.save(json: json);
}
