import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/app_preferences_repository.dart';

@lazySingleton
class SetSoundOnUseCase {
  const SetSoundOnUseCase({required IAppPreferencesRepository repository})
    : _repository = repository;

  final IAppPreferencesRepository _repository;

  ResultFuture<void> call({required bool value}) =>
      _repository.setSoundOn(value: value);
}
