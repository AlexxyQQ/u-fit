import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/phone_events_repository.dart';

@lazySingleton
class AnswerCallerNameUseCase {
  const AnswerCallerNameUseCase({required IPhoneEventsRepository repository})
    : _repository = repository;

  final IPhoneEventsRepository _repository;

  ResultFuture<void> call({required String number}) =>
      _repository.answerCallerName(number: number);
}
