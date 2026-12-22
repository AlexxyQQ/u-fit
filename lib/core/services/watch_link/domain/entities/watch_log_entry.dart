import 'package:equatable/equatable.dart';

import '../enums/watch_log_kind.dart';

class WatchLogEntry extends Equatable {
  const WatchLogEntry({
    required this.sequence,
    required this.at,
    required this.kind,
    required this.text,
  });

  final int sequence;
  final DateTime at;
  final WatchLogKind kind;
  final String text;

  @override
  List<Object?> get props => [sequence, at, kind, text];
}
