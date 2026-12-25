import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../health/domain/entities/health_day.dart';
import '../../../health/domain/usecases/get_health_history_use_case.dart';
import '../../../health/domain/usecases/observe_health_history_use_case.dart';
import '../../../health/domain/usecases/sync_health_history_use_case.dart';
import '../../../health/presentation/reports/sleep_report.dart';
import '../../../watch_settings/domain/usecases/read_step_goal_use_case.dart';
import '../../../watch_settings/domain/usecases/read_watch_option_use_case.dart';
import '../../../watch_settings/domain/usecases/set_step_goal_use_case.dart';
import '../../../watch_settings/domain/usecases/set_watch_option_use_case.dart';
import '../enums/about_metric.dart';
import '../models/about_row.dart';

part 'about_you_state.dart';

@injectable
class AboutYouCubit extends Cubit<AboutYouState> {
  AboutYouCubit({
    required ReadWatchOptionUseCase readOption,
    required SetWatchOptionUseCase setOption,
    required ReadStepGoalUseCase readStepGoal,
    required SetStepGoalUseCase setStepGoal,
    required GetHealthHistoryUseCase getHistory,
    required ObserveHealthHistoryUseCase observeHistory,
    required SyncHealthHistoryUseCase syncHistory,
  }) : _readOption = readOption,
       _setOption = setOption,
       _readStepGoal = readStepGoal,
       _setStepGoal = setStepGoal,
       _syncHistory = syncHistory,
       super(AboutYouState(today: DateTime.now(), days: getHistory())) {
    _historySubscription = observeHistory().listen((days) {
      if (!isClosed) {
        emit(state.copyWith(days: days));
      }
    });
  }

  static const Duration saveDelay = Duration(milliseconds: 600);

  final ReadWatchOptionUseCase _readOption;
  final SetWatchOptionUseCase _setOption;
  final ReadStepGoalUseCase _readStepGoal;
  final SetStepGoalUseCase _setStepGoal;
  final SyncHealthHistoryUseCase _syncHistory;

  Timer? _timer;
  StreamSubscription<List<HealthDay>>? _historySubscription;
  List<int>? _unsavedProfile;
  int? _unsavedGoal;

  Future<void> load({required bool sync}) async {
    emit(state.copyWith(failure: () => null));
    final profile = await _readOption(option: WatchOption.profile);
    if (isClosed) {
      return;
    }
    emit(
      profile.fold(
        (failure) => state.copyWith(failure: () => failure),
        (values) => state.copyWith(profile: values),
      ),
    );
    if (sync) {
      final result = await _syncHistory();
      if (isClosed) {
        return;
      }
      emit(state.copyWith(days: result.getOrElse((_) => state.days)));
    }
    final goal = await _readStepGoal();
    if (isClosed || state.stepGoal != null) {
      return;
    }
    goal.fold((_) {}, (steps) {
      if (steps > 0) {
        emit(state.copyWith(stepGoal: steps));
      }
    });
  }

  void changeProfile({int? heightCm, int? weightKg, int? age, int? sex}) {
    if (state.profile == null) {
      return;
    }
    final profile = [
      heightCm ?? state.heightCm,
      weightKg ?? state.weightKg,
      age ?? state.age,
      sex ?? state.sex,
    ];
    _unsavedProfile = profile;
    emit(state.copyWith(profile: profile, failure: () => null));
    _saveSoon();
  }

  void changeStepGoal({required int steps}) {
    _unsavedGoal = steps;
    emit(state.copyWith(stepGoal: steps, failure: () => null));
    _saveSoon();
  }

  void _saveSoon() {
    _timer?.cancel();
    _timer = Timer(saveDelay, () => unawaited(save()));
  }

  Future<void> save() async {
    _timer?.cancel();
    final profile = _unsavedProfile;
    final goal = _unsavedGoal;
    _unsavedProfile = null;
    _unsavedGoal = null;
    Failure? failed;
    if (profile != null) {
      final result = await _setOption(
        option: WatchOption.profile,
        values: profile,
      );
      result.fold((failure) => failed = failure, (_) {});
    }
    if (goal != null) {
      final result = await _setStepGoal(steps: goal);
      result.fold((failure) => failed = failure, (_) {});
    }
    if (failed != null && !isClosed) {
      emit(state.copyWith(failure: () => failed));
    }
  }

  @override
  Future<void> close() async {
    await save();
    await _historySubscription?.cancel();
    return super.close();
  }
}
