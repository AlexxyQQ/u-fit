import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/discovered_watch.dart';
import '../repositories/watch_connection_repository.dart';

@lazySingleton
class ScanForWatchesUseCase {
  const ScanForWatchesUseCase({required IWatchConnectionRepository repository})
    : _repository = repository;

  static const Duration timeout = Duration(seconds: 15);

  final IWatchConnectionRepository _repository;

  ResultFuture<Stream<List<DiscoveredWatch>>> call() async {
    final result = await _repository.startScan(timeout: timeout);
    return result.map(
      (scan) => scan.map(
        (watches) => [
          ...watches.where((watch) => watch.name.isNotEmpty),
          ...watches.where((watch) => watch.name.isEmpty),
        ],
      ),
    );
  }
}
