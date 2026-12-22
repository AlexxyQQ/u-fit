import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/services/watch_link/domain/entities/watch_log_entry.dart';
import '../../domain/usecases/clear_watch_log_use_case.dart';
import '../../domain/usecases/observe_watch_log_use_case.dart';

part 'watch_log_state.dart';

@injectable
class WatchLogCubit extends Cubit<WatchLogState> {
  WatchLogCubit({
    required ObserveWatchLogUseCase observeLog,
    required ClearWatchLogUseCase clearLog,
  }) : _clearLog = clearLog,
       super(const WatchLogState()) {
    _subscription = observeLog().listen(
      (entries) => emit(WatchLogState(entries: entries)),
      onError: addError,
    );
  }

  final ClearWatchLogUseCase _clearLog;
  late final StreamSubscription<List<WatchLogEntry>> _subscription;

  void clear() => _clearLog();

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
