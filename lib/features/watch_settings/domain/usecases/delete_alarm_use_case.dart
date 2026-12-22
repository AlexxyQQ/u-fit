import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class DeleteAlarmUseCase {
  const DeleteAlarmUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;

  final IWatchSettingsRepository _repository;

  ResultFuture<void> call({required int id}) => _repository.deleteAlarm(id: id);
}
