import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/about_you/presentation/bloc/about_you_cubit.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/domain/usecases/get_health_history_use_case.dart';
import 'package:ultima_companion/features/health/domain/usecases/observe_health_history_use_case.dart';
import 'package:ultima_companion/features/health/domain/usecases/sync_health_history_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_step_goal_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/set_step_goal_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/set_watch_option_use_case.dart';

class AboutYouReadMock extends Mock implements ReadWatchOptionUseCase {}

class AboutYouSetMock extends Mock implements SetWatchOptionUseCase {}

class AboutYouReadGoalMock extends Mock implements ReadStepGoalUseCase {}

class AboutYouSetGoalMock extends Mock implements SetStepGoalUseCase {}

class AboutYouHistoryMock extends Mock implements GetHealthHistoryUseCase {}

class AboutYouSyncMock extends Mock implements SyncHealthHistoryUseCase {}

class AboutYouObserveMock extends Mock implements ObserveHealthHistoryUseCase {}

class AboutYouHarness {
  AboutYouHarness({
    List<int> profile = const [175, 70, 25, 0],
    List<HealthDay> saved = const [],
    int? goal,
  }) {
    registerFallbackValue(WatchOption.profile);
    when(() => history()).thenReturn(saved);
    when(() => observe()).thenAnswer((_) => const Stream.empty());
    when(
      () => read(option: any(named: 'option')),
    ).thenAnswer((_) async => Right(profile));
    when(
      () => write(
        option: any(named: 'option'),
        values: any(named: 'values'),
      ),
    ).thenAnswer((_) async => const Right([]));
    when(() => readGoal()).thenAnswer(
      (_) async => goal == null ? const Left(Failure.unknown()) : Right(goal),
    );
  }

  final AboutYouReadMock read = AboutYouReadMock();
  final AboutYouSetMock write = AboutYouSetMock();
  final AboutYouReadGoalMock readGoal = AboutYouReadGoalMock();
  final AboutYouSetGoalMock setGoal = AboutYouSetGoalMock();
  final AboutYouHistoryMock history = AboutYouHistoryMock();
  final AboutYouSyncMock sync = AboutYouSyncMock();
  final AboutYouObserveMock observe = AboutYouObserveMock();

  AboutYouCubit cubit() => AboutYouCubit(
    readOption: read,
    setOption: write,
    readStepGoal: readGoal,
    setStepGoal: setGoal,
    getHistory: history,
    observeHistory: observe,
    syncHistory: sync,
  );
}
