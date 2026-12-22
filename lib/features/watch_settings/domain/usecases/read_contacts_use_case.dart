import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_contact.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class ReadContactsUseCase {
  const ReadContactsUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;

  final IWatchSettingsRepository _repository;

  ResultFuture<List<WatchContact>> call() => _repository.readContacts();
}
