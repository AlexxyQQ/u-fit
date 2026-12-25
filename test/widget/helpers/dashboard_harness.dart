import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/about_you/presentation/bloc/about_you_cubit.dart';
import 'package:ultima_companion/features/exercise/presentation/bloc/exercise_bloc.dart';
import 'package:ultima_companion/features/exercise/presentation/enums/exercise_status.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/domain/usecases/get_health_history_use_case.dart';
import 'package:ultima_companion/features/health/domain/usecases/observe_health_history_use_case.dart';
import 'package:ultima_companion/features/health/domain/usecases/sync_health_history_use_case.dart';
import 'package:ultima_companion/features/home/presentation/bloc/watch_dashboard_cubit.dart';
import 'package:ultima_companion/features/phone_events/presentation/bloc/phone_events_bloc.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/observe_active_watch_face_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/observe_face_live_data_use_case.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/face_live_cubit.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/watch_faces_bloc.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/check_saved_settings_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/find_watch_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/keep_watch_settings_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_step_goal_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/restore_saved_settings_use_case.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_controls_bloc.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_settings_bloc.dart';
import 'package:ultima_companion/features/weather/presentation/bloc/weather_bloc.dart';

import 'connected_apps_stub.dart';
import 'drive_backup_stub.dart';

class DashboardWatch
    extends MockBloc<WatchConnectionEvent, WatchConnectionState>
    implements WatchConnectionBloc {}

class DashboardEvents extends MockBloc<PhoneEventsEvent, PhoneEventsState>
    implements PhoneEventsBloc {}

class DashboardWeather extends MockBloc<WeatherEvent, WeatherState>
    implements WeatherBloc {}

class DashboardFaces extends MockBloc<WatchFacesEvent, WatchFacesState>
    implements WatchFacesBloc {}

class DashboardLive extends Mock implements ObserveFaceLiveDataUseCase {}

class DashboardHistory extends Mock implements GetHealthHistoryUseCase {}

class DashboardSync extends Mock implements SyncHealthHistoryUseCase {}

class DashboardObserveHistory extends Mock
    implements ObserveHealthHistoryUseCase {}

class DashboardGoal extends Mock implements ReadStepGoalUseCase {}

class DashboardFind extends Mock implements FindWatchUseCase {}

class DashboardOption extends Mock implements ReadWatchOptionUseCase {}

class DashboardControls extends MockBloc<WatchControlsEvent, WatchControlsState>
    implements WatchControlsBloc {}

class DashboardSettings extends MockBloc<WatchSettingsEvent, WatchSettingsState>
    implements WatchSettingsBloc {}

class DashboardAbout extends MockCubit<AboutYouState>
    implements AboutYouCubit {}

class DashboardExercise extends MockBloc<ExerciseEvent, ExerciseState>
    implements ExerciseBloc {}

class DashboardCheck extends Mock implements CheckSavedSettingsUseCase {}

class DashboardRestore extends Mock implements RestoreSavedSettingsUseCase {}

class DashboardKeep extends Mock implements KeepWatchSettingsUseCase {}

class DashboardObserveFace extends Mock
    implements ObserveActiveWatchFaceUseCase {}

class DashboardHarness {
  DashboardHarness({
    WatchConnectionState connection = const WatchConnectionState(),
    List<HealthDay> saved = const [],
  }) {
    when(() => watch.state).thenReturn(connection);
    when(() => events.state).thenReturn(const PhoneEventsState());
    when(() => weather.state).thenReturn(const WeatherState());
    when(() => faces.state).thenReturn(const WatchFacesState());
    when(() => live()).thenAnswer((_) => const Stream.empty());
    when(() => observeFace()).thenAnswer((_) => const Stream.empty());
    when(() => controls.state).thenReturn(const WatchControlsState());
    when(() => settings.state).thenReturn(const WatchSettingsState());
    when(() => about.state).thenReturn(AboutYouState(today: DateTime(2026)));
    when(
      () => exercise.state,
    ).thenReturn(const ExerciseState(status: ExerciseStatus.ready));
    when(() => history()).thenReturn(saved);
    when(() => observeHistory()).thenAnswer((_) => const Stream.empty());
    when(() => sync()).thenAnswer((_) async => const Left(Failure.unknown()));
    when(() => goal()).thenAnswer((_) async => const Left(Failure.unknown()));
    when(() => find()).thenAnswer((_) async => const Right(null));
    when(() => check()).thenAnswer((_) async => const Right(0));
    when(
      () => option(option: WatchOption.dailyGoals),
    ).thenAnswer((_) async => const Left(Failure.unknown()));
    when(
      () => option(option: WatchOption.profile),
    ).thenAnswer((_) async => const Left(Failure.unknown()));
  }

  final DashboardWatch watch = DashboardWatch();
  final DashboardEvents events = DashboardEvents();
  final DashboardWeather weather = DashboardWeather();
  final DashboardFaces faces = DashboardFaces();
  final DashboardLive live = DashboardLive();
  final DashboardHistory history = DashboardHistory();
  final DashboardSync sync = DashboardSync();
  final DashboardGoal goal = DashboardGoal();
  final DashboardFind find = DashboardFind();
  final DashboardOption option = DashboardOption();
  final DashboardControls controls = DashboardControls();
  final DashboardSettings settings = DashboardSettings();
  final DashboardAbout about = DashboardAbout();
  final DashboardExercise exercise = DashboardExercise();
  final DashboardCheck check = DashboardCheck();
  final DashboardRestore restore = DashboardRestore();
  final DashboardKeep keep = DashboardKeep();
  final DashboardObserveFace observeFace = DashboardObserveFace();
  final DashboardObserveHistory observeHistory = DashboardObserveHistory();

  GetIt register(GetIt locator) {
    DriveBackupCubitStub.register(locator);
    ConnectedAppsCubitStub.register(locator);
    return locator
      ..registerFactory<WatchFacesBloc>(() => faces)
      ..registerFactory<FaceLiveCubit>(() => FaceLiveCubit(observe: live))
      ..registerFactory<WatchControlsBloc>(() => controls)
      ..registerFactory<WatchSettingsBloc>(() => settings)
      ..registerFactory<AboutYouCubit>(() => about)
      ..registerFactory<ExerciseBloc>(() => exercise)
      ..registerFactory<WatchDashboardCubit>(
        () => WatchDashboardCubit(
          getHistory: history,
          syncHistory: sync,
          observeHistory: observeHistory,
          readStepGoal: goal,
          readOption: option,
          findWatch: find,
          checkSettings: check,
          restoreSettings: restore,
          keepSettings: keep,
          observeFace: observeFace,
        ),
      );
  }

  Widget wrap(Widget child) => MultiBlocProvider(
    providers: [
      BlocProvider<WatchConnectionBloc>.value(value: watch),
      BlocProvider<PhoneEventsBloc>.value(value: events),
      BlocProvider<WeatherBloc>.value(value: weather),
    ],
    child: child,
  );
}
