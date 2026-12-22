import 'package:injectable/injectable.dart';
import '../../../../core/error/typedef.dart';
import '../repositories/custom_face_drafts_repository.dart';

@lazySingleton
class LoadCustomFaceDraftsUseCase {
  const LoadCustomFaceDraftsUseCase({
    required ICustomFaceDraftsRepository repository,
  }) : _repository = repository;
  final ICustomFaceDraftsRepository _repository;
  ResultFuture<String?> call() => _repository.load();
}
