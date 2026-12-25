import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/health_records.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../watch_settings/domain/usecases/read_step_goal_use_case.dart';
import '../../../watch_settings/domain/usecases/read_watch_option_use_case.dart';
import '../../domain/entities/health_day.dart';
import '../../domain/usecases/delete_health_day_use_case.dart';
import '../../domain/usecases/delete_health_section_use_case.dart';
import '../../domain/usecases/edit_health_section_use_case.dart';
import '../../domain/usecases/get_health_history_use_case.dart';
import '../../domain/usecases/sync_health_history_use_case.dart';
import '../enums/health_metric.dart';
import '../enums/health_notice.dart';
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
    required EditHealthSectionUseCase editSection,
    required DeleteHealthSectionUseCase deleteSection,
    required DeleteHealthDayUseCase deleteDay,
    required ReadStepGoalUseCase readStepGoal,
    required ReadWatchOptionUseCase readOption,
  }) : _syncHistory = syncHistory,
       _editSection = editSection,
       _deleteSection = deleteSection,
       _deleteDay = deleteDay,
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
  final EditHealthSectionUseCase _editSection;
  final DeleteHealthSectionUseCase _deleteSection;
  final DeleteHealthDayUseCase _deleteDay;
  final ReadStepGoalUseCase _readStepGoal;
  final ReadWatchOptionUseCase _readOption;

  void sort({required ReportSort sort}) => emit(state.copyWith(sort: sort));

  Future<void> edit({
    required DateTime date,
    required Map<String, int?> values,
  }) => _change(
    result: _editSection(
      day: state.report.compose(date: date, values: values),
      section: state.report.section,
    ),
    done: HealthNotice.edited,
  );

  Future<void> deleteMetric({required DateTime date}) => _change(
    result: _deleteSection(date: date, section: state.report.section),
    done: HealthNotice.metricDeleted,
  );

  Future<void> deleteDay({required DateTime date}) => _change(
    result: _deleteDay(date: date),
    done: HealthNotice.dayDeleted,
  );

  Future<void> _change({
    required ResultFuture<List<HealthDay>> result,
    required HealthNotice done,
  }) async {
    final saved = await result;
    if (isClosed) {
      return;
    }
    emit(
      saved.fold(
        (failure) => state.copyWith(notice: () => HealthNotice.failed),
        (days) => state.copyWith(days: days, notice: () => done),
      ),
    );
    emit(state.copyWith(notice: () => null));
  }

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
