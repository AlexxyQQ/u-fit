import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../health/domain/entities/health_day.dart';
import '../../../health/domain/usecases/get_health_history_use_case.dart';
import '../../../health/domain/usecases/observe_health_history_use_case.dart';
import '../../../health/domain/usecases/sync_health_history_use_case.dart';
import '../../../watch_faces/domain/entities/active_watch_face.dart';
import '../../../watch_faces/domain/usecases/observe_active_watch_face_use_case.dart';
import '../../../watch_settings/domain/usecases/check_saved_settings_use_case.dart';
import '../../../watch_settings/domain/usecases/find_watch_use_case.dart';
import '../../../watch_settings/domain/usecases/keep_watch_settings_use_case.dart';
import '../../../watch_settings/domain/usecases/read_step_goal_use_case.dart';
import '../../../watch_settings/domain/usecases/read_watch_option_use_case.dart';
import '../../../watch_settings/domain/usecases/restore_saved_settings_use_case.dart';
import '../enums/dashboard_notice.dart';

part 'watch_dashboard_state.dart';

@injectable
class WatchDashboardCubit extends Cubit<WatchDashboardState> {
  WatchDashboardCubit({
    required GetHealthHistoryUseCase getHistory,
    required ObserveHealthHistoryUseCase observeHistory,
    required SyncHealthHistoryUseCase syncHistory,
    required ReadStepGoalUseCase readStepGoal,
    required ReadWatchOptionUseCase readOption,
    required FindWatchUseCase findWatch,
    required CheckSavedSettingsUseCase checkSettings,
    required RestoreSavedSettingsUseCase restoreSettings,
    required KeepWatchSettingsUseCase keepSettings,
    required ObserveActiveWatchFaceUseCase observeFace,
  }) : _observeFace = observeFace,
       _syncHistory = syncHistory,
       _observeHistory = observeHistory,
       _readStepGoal = readStepGoal,
       _readOption = readOption,
       _findWatch = findWatch,
       _checkSettings = checkSettings,
       _restoreSettings = restoreSettings,
       _keepSettings = keepSettings,
       super(WatchDashboardState(days: getHistory())) {
    _historySubscription = _observeHistory().listen(_onHistory);
  }

  final SyncHealthHistoryUseCase _syncHistory;
  final ObserveHealthHistoryUseCase _observeHistory;
  final ReadStepGoalUseCase _readStepGoal;
  final ReadWatchOptionUseCase _readOption;
  final FindWatchUseCase _findWatch;
  final CheckSavedSettingsUseCase _checkSettings;
  final RestoreSavedSettingsUseCase _restoreSettings;
  final KeepWatchSettingsUseCase _keepSettings;
  final ObserveActiveWatchFaceUseCase _observeFace;
  StreamSubscription<Either<Failure, ActiveWatchFace>>? _faceSubscription;
  StreamSubscription<List<HealthDay>>? _historySubscription;

  void _onHistory(List<HealthDay> days) {
    if (!isClosed && !state.syncing) {
      emit(state.copyWith(days: days, syncedAt: DateTime.now()));
    }
  }

  void watchFace() {
    unawaited(_faceSubscription?.cancel());
    _faceSubscription = _observeFace().listen((result) {
      if (!isClosed) {
        emit(
          result.fold(
            (_) => state.copyWith(faceFailed: true),
            (face) => state.copyWith(face: face, faceFailed: false),
          ),
        );
      }
    });
  }

  @override
  Future<void> close() async {
    await _faceSubscription?.cancel();
    await _historySubscription?.cancel();
    return super.close();
  }

  Future<void> sync({bool quiet = false}) async {
    if (state.syncing) {
      return;
    }
    emit(state.copyWith(syncing: true));
    final result = await _syncHistory();
    if (result.isLeft()) {
      if (!isClosed) {
        final idle = state.copyWith(syncing: false);
        emit(quiet ? idle : idle.notified(notice: DashboardNotice.syncFailed));
      }
      return;
    }
    final goal = await _readStepGoal();
    final goals = await _readOption(option: WatchOption.dailyGoals);
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        syncing: false,
        days: result.getOrElse((_) => state.days),
        stepGoal: goal.fold((_) => null, (steps) => steps > 0 ? steps : null),
        calorieGoal: goals.fold(
          (_) => null,
          (values) => values.length > 1 && values[1] > 0 ? values[1] : null,
        ),
        syncedAt: DateTime.now(),
      ),
    );
  }

  Future<void> find() async {
    final result = await _findWatch();
    if (isClosed) {
      return;
    }
    emit(
      state.notified(
        notice: result.isRight()
            ? DashboardNotice.buzzing
            : DashboardNotice.findFailed,
      ),
    );
  }

  /// Counts the saved settings the watch no longer holds, as after a reset.
  Future<void> checkSettings() async {
    final result = await _checkSettings();
    if (!isClosed) {
      emit(state.copyWith(settingsDiffer: result.getOrElse((_) => 0)));
    }
  }

  Future<void> restoreSettings() async {
    final result = await _restoreSettings();
    if (isClosed) {
      return;
    }
    final failed = result.fold((_) => -1, (sent) => sent.failed);
    emit(
      state
          .copyWith(settingsDiffer: failed < 0 ? state.settingsDiffer : failed)
          .notified(
            notice: failed == 0
                ? DashboardNotice.restored
                : DashboardNotice.restoreFailed,
          ),
    );
  }

  Future<void> keepSettings() async {
    await _keepSettings();
    if (!isClosed) {
      emit(state.copyWith(settingsDiffer: 0));
    }
  }
}
