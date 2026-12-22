import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/connected_apps/domain/entities/connected_app_status.dart';
import 'package:ultima_companion/features/connected_apps/domain/entities/connected_apps_overview.dart';
import 'package:ultima_companion/features/connected_apps/domain/enums/connected_app_kind.dart';
import 'package:ultima_companion/features/connected_apps/domain/enums/connected_app_state.dart';
import 'package:ultima_companion/features/connected_apps/domain/params/connect_app_params.dart';
import 'package:ultima_companion/features/connected_apps/domain/usecases/connect_app_use_case.dart';
import 'package:ultima_companion/features/connected_apps/domain/usecases/disconnect_app_use_case.dart';
import 'package:ultima_companion/features/connected_apps/domain/usecases/export_health_data_use_case.dart';
import 'package:ultima_companion/features/connected_apps/domain/usecases/get_connected_apps_use_case.dart';
import 'package:ultima_companion/features/connected_apps/domain/usecases/prepare_strava_auth_use_case.dart';
import 'package:ultima_companion/features/connected_apps/domain/usecases/sync_connected_app_use_case.dart';
import 'package:ultima_companion/features/connected_apps/presentation/bloc/connected_apps_cubit.dart';
import 'package:ultima_companion/features/connected_apps/presentation/enums/connected_apps_notice.dart';
import 'package:ultima_companion/features/connected_apps/presentation/enums/connected_apps_operation.dart';

class _MockGetConnectedApps extends Mock implements GetConnectedAppsUseCase {}

class _MockPrepareStravaAuth extends Mock implements PrepareStravaAuthUseCase {}

class _MockConnectApp extends Mock implements ConnectAppUseCase {}

class _MockDisconnectApp extends Mock implements DisconnectAppUseCase {}

class _MockSyncConnectedApp extends Mock implements SyncConnectedAppUseCase {}

class _MockExportHealthData extends Mock implements ExportHealthDataUseCase {}

void main() {
  late _MockGetConnectedApps getConnectedApps;
  late _MockPrepareStravaAuth prepareStravaAuth;
  late _MockConnectApp connectApp;
  late _MockDisconnectApp disconnectApp;
  late _MockSyncConnectedApp syncConnectedApp;
  late _MockExportHealthData exportHealthData;

  const baseOverview = ConnectedAppsOverview(
    strava: ConnectedAppStatus(kind: ConnectedAppKind.strava),
    appleHealth: ConnectedAppStatus(
      kind: ConnectedAppKind.appleHealth,
      state: ConnectedAppState.unavailable,
    ),
    healthConnect: ConnectedAppStatus(kind: ConnectedAppKind.healthConnect),
  );

  const connectedOverview = ConnectedAppsOverview(
    strava: ConnectedAppStatus(kind: ConnectedAppKind.strava),
    appleHealth: ConnectedAppStatus(
      kind: ConnectedAppKind.appleHealth,
      state: ConnectedAppState.unavailable,
    ),
    healthConnect: ConnectedAppStatus(
      kind: ConnectedAppKind.healthConnect,
      state: ConnectedAppState.connected,
    ),
  );

  setUpAll(() {
    registerFallbackValue(
      const ConnectAppParams(kind: ConnectedAppKind.healthConnect),
    );
    registerFallbackValue(ConnectedAppKind.healthConnect);
  });

  setUp(() {
    getConnectedApps = _MockGetConnectedApps();
    prepareStravaAuth = _MockPrepareStravaAuth();
    connectApp = _MockConnectApp();
    disconnectApp = _MockDisconnectApp();
    syncConnectedApp = _MockSyncConnectedApp();
    exportHealthData = _MockExportHealthData();

    when(
      () => getConnectedApps(),
    ).thenAnswer((_) async => const Right(baseOverview));
  });

  ConnectedAppsCubit buildCubit() => ConnectedAppsCubit(
    getConnectedApps: getConnectedApps,
    prepareStravaAuth: prepareStravaAuth,
    connectApp: connectApp,
    disconnectApp: disconnectApp,
    syncConnectedApp: syncConnectedApp,
    exportHealthData: exportHealthData,
  );

  blocTest<ConnectedAppsCubit, ConnectedAppsState>(
    'loads overview on creation and connects Health Connect',
    setUp: () {
      when(
        () => connectApp(params: any(named: 'params')),
      ).thenAnswer((_) async => const Right(connectedOverview));
    },
    build: buildCubit,
    act: (cubit) async {
      await Future<void>.delayed(Duration.zero);
      await cubit.connect(kind: ConnectedAppKind.healthConnect);
    },
    expect: () => [
      const ConnectedAppsState(overview: baseOverview),
      const ConnectedAppsState(
        overview: baseOverview,
        operation: ConnectedAppsOperation.connecting,
        activeKind: ConnectedAppKind.healthConnect,
      ),
      const ConnectedAppsState(
        overview: connectedOverview,
        notice: ConnectedAppsNotice.connected,
      ),
    ],
  );

  blocTest<ConnectedAppsCubit, ConnectedAppsState>(
    'emits exported notice when CSV export returns a file path',
    setUp: () {
      when(
        () => exportHealthData(),
      ).thenAnswer((_) async => const Right('/tmp/u-fit.csv'));
    },
    build: buildCubit,
    act: (cubit) async {
      await Future<void>.delayed(Duration.zero);
      await cubit.exportCsv();
    },
    expect: () => [
      const ConnectedAppsState(overview: baseOverview),
      const ConnectedAppsState(
        overview: baseOverview,
        operation: ConnectedAppsOperation.exporting,
      ),
      const ConnectedAppsState(
        overview: baseOverview,
        notice: ConnectedAppsNotice.exported,
      ),
    ],
  );

  blocTest<ConnectedAppsCubit, ConnectedAppsState>(
    'emits failure when sync fails',
    setUp: () {
      when(
        () => syncConnectedApp(kind: ConnectedAppKind.strava),
      ).thenAnswer((_) async => const Left(Failure.unknown()));
    },
    build: buildCubit,
    act: (cubit) async {
      await Future<void>.delayed(Duration.zero);
      await cubit.sync(kind: ConnectedAppKind.strava);
    },
    expect: () => [
      const ConnectedAppsState(overview: baseOverview),
      const ConnectedAppsState(
        overview: baseOverview,
        operation: ConnectedAppsOperation.syncing,
        activeKind: ConnectedAppKind.strava,
      ),
      const ConnectedAppsState(
        overview: baseOverview,
        failure: Failure.unknown(),
      ),
    ],
  );
}
