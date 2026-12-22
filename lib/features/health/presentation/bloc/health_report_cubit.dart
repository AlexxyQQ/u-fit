import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/services/watch_link/domain/entities/health_records.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../watch_settings/domain/usecases/read_step_goal_use_case.dart';
import '../../../watch_settings/domain/usecases/read_watch_option_use_case.dart';
import '../../domain/entities/health_day.dart';
import '../../domain/usecases/get_health_history_use_case.dart';
import '../../domain/usecases/sync_health_history_use_case.dart';
import '../enums/health_metric.dart';
import '../enums/report_sort.dart';
import '../reports/health_report.dart';
import '../reports/report_day.dart';

part 'health_report_state.dart';

@injectable
class HealthReportCubit extends Cubit<HealthReportState> {
  HealthReportCubit({
    @factoryParam required HealthMetric metric,
    required GetHealthHistoryUseCase getHistory,
    required SyncHealthHistoryUseCase syncHistory,
    required ReadStepGoalUseCase readStepGoal,
    required ReadWatchOptionUseCase readOption,
  }) : _syncHistory = syncHistory,
       _readStepGoal = readStepGoal,
       _readOption = readOption,
       super(
         HealthReportState(
           metric: metric,
           today: HealthReportState.midnight(DateTime.now()),
           days: getHistory(),
         ),
       );

  final SyncHealthHistoryUseCase _syncHistory;
  final ReadStepGoalUseCase _readStepGoal;
  final ReadWatchOptionUseCase _readOption;

  void sort({required ReportSort sort}) => emit(state.copyWith(sort: sort));

  Future<void> sync() async {
    if (state.syncing) {
      return;
    }
    emit(state.copyWith(syncing: true));
    final result = await _syncHistory();
    final stepGoal = await _readStepGoal();
    final goals = await _readOption(option: WatchOption.dailyGoals);
    final profile = await _readOption(option: WatchOption.profile);
    if (isClosed) {
      return;
    }
    int? positive(List<int> values, int index) =>
        values.length > index && values[index] > 0 ? values[index] : null;
    emit(
      state.copyWith(
        syncing: false,
        today: HealthReportState.midnight(DateTime.now()),
        days: result.getOrElse((_) => state.days),
        stepGoal: stepGoal.fold((_) => null, (steps) => positive([steps], 0)),
        calorieGoal: goals.fold((_) => null, (values) => positive(values, 1)),
        age: profile.fold((_) => null, (values) => positive(values, 2)),
      ),
    );
  }
}
