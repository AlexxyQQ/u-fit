import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_test_repository.dart';

@lazySingleton
class SendRawFrameUseCase {
  const SendRawFrameUseCase({required IWatchTestRepository repository})
    : _repository = repository;

  final IWatchTestRepository _repository;

  ResultFuture<void> call({required String hex}) =>
      _repository.sendRawFrame(hex: hex);
}
