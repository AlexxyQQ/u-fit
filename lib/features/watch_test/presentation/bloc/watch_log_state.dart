part of 'watch_log_cubit.dart';

class WatchLogState extends Equatable {
  const WatchLogState({this.entries = const []});

  final List<WatchLogEntry> entries;

  @override
  List<Object?> get props => [entries];
}
