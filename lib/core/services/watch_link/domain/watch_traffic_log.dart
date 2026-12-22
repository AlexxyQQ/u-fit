import 'entities/watch_log_entry.dart';
import 'enums/watch_log_kind.dart';

abstract interface class IWatchTrafficLog {
  List<WatchLogEntry> get entries;

  Stream<List<WatchLogEntry>> get changes;

  void add({required WatchLogKind kind, required String text});

  void clear();
}
