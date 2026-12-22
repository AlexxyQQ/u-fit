import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

import '../../logger/domain/logger_service.dart';
import '../domain/entities/watch_log_entry.dart';
import '../domain/enums/watch_log_kind.dart';
import '../domain/watch_traffic_log.dart';

@LazySingleton(as: IWatchTrafficLog)
class WatchTrafficLogImpl implements IWatchTrafficLog {
  WatchTrafficLogImpl({required ILoggerService logger}) : _logger = logger;

  static const int capacity = 500;
  static const String _name = 'WatchLink';

  final ILoggerService _logger;
  final BehaviorSubject<List<WatchLogEntry>> _entries = BehaviorSubject.seeded(
    const [],
  );
  int _sequence = 0;

  @override
  List<WatchLogEntry> get entries => _entries.value;

  @override
  Stream<List<WatchLogEntry>> get changes => _entries.stream;

  @override
  void add({required WatchLogKind kind, required String text}) {
    _logger.info('${kind.name.toUpperCase()} $text', name: _name);
    final entry = WatchLogEntry(
      sequence: _sequence++,
      at: DateTime.now(),
      kind: kind,
      text: text,
    );
    _entries.add(List.unmodifiable([entry, ...entries.take(capacity - 1)]));
  }

  @override
  void clear() => _entries.add(const []);
}
