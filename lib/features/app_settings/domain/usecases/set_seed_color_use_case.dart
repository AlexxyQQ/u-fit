import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/app_preferences_repository.dart';

@lazySingleton
class SetSeedColorUseCase {
  const SetSeedColorUseCase({required IAppPreferencesRepository repository})
    : _repository = repository;

  final IAppPreferencesRepository _repository;

  ResultFuture<void> call({required int argb}) =>
      _repository.setSeedColor(argb: argb);
}
