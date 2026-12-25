import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/discovered_watch.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_link_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_link_status.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/watch_connection/domain/entities/remembered_watch.dart';
import 'package:ultima_companion/features/watch_connection/domain/repositories/watch_connection_repository.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/check_background_run_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/connect_watch_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/disconnect_watch_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/forget_watch_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/get_remembered_watch_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/observe_watch_link_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/reconnect_last_watch_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/request_background_run_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/scan_for_watches_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/stop_watch_scan_use_case.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';
import 'package:ultima_companion/features/watch_connection/presentation/enums/watch_connection_action.dart';

class _MockRepository extends Mock implements IWatchConnectionRepository {}

void main() {
  const watch = DiscoveredWatch(id: 'id', name: 'Watch', rssi: -50);
  const stored = RememberedWatch(id: 'id', name: 'Watch', autoReconnect: true);
  const connected = WatchLinkState(
    status: WatchLinkStatus.connected,
    deviceId: 'id',
  );
  const failure = Failure.unknown();

  late _MockRepository repository;

  setUp(() {
    repository = _MockRepository();
    when(() => repository.linkStates).thenAnswer((_) => const Stream.empty());
    when(
      () => repository.sessionStates,
    ).thenAnswer((_) => const Stream.empty());
    when(repository.reconnectLast).thenAnswer((_) async => const Right(null));
    when(repository.remembered).thenAnswer((_) async => const Right(stored));
    when(repository.stopScan).thenAnswer((_) async => const Right(null));
    when(repository.disconnect).thenAnswer((_) async => const Right(null));
  });

  WatchConnectionBloc build() => WatchConnectionBloc(
    scan: ScanForWatchesUseCase(repository: repository),
    stopScan: StopWatchScanUseCase(repository: repository),
    observeLink: ObserveWatchLinkUseCase(repository: repository),
    observeSession: ObserveWatchSessionUseCase(repository: repository),
    connect: ConnectWatchUseCase(repository: repository),
    disconnect: DisconnectWatchUseCase(repository: repository),
    reconnectLast: ReconnectLastWatchUseCase(repository: repository),
    forget: ForgetWatchUseCase(repository: repository),
    remembered: GetRememberedWatchUseCase(repository: repository),
    checkBackgroundRun: CheckBackgroundRunUseCase(repository: repository),
    requestBackgroundRun: RequestBackgroundRunUseCase(repository: repository),
  );

  blocTest<WatchConnectionBloc, WatchConnectionState>(
    'asks the system whether battery saving may stop the link',
    setUp: () => when(
      repository.backgroundUnrestricted,
    ).thenAnswer((_) async => const Right(false)),
    build: build,
    act: (bloc) => bloc.add(const WatchBackgroundChecked()),
    expect: () => const [WatchConnectionState(backgroundUnrestricted: false)],
  );

  blocTest<WatchConnectionBloc, WatchConnectionState>(
    'a failed background check leaves the row hidden',
    setUp: () => when(
      repository.backgroundUnrestricted,
    ).thenAnswer((_) async => const Left(failure)),
    build: build,
    act: (bloc) => bloc.add(const WatchBackgroundChecked()),
    expect: () => const [WatchConnectionState()],
  );

  blocTest<WatchConnectionBloc, WatchConnectionState>(
    'opens the system battery prompt on request',
    setUp: () => when(
      repository.requestBackgroundUnrestricted,
    ).thenAnswer((_) async => const Right(null)),
    build: build,
    act: (bloc) => bloc.add(const WatchBackgroundRequested()),
    verify: (_) => verify(repository.requestBackgroundUnrestricted).called(1),
  );

  blocTest<WatchConnectionBloc, WatchConnectionState>(
    'start loads the remembered watch, reconnects and follows the link',
    setUp: () => when(
      () => repository.linkStates,
    ).thenAnswer((_) => Stream.value(connected)),
    build: build,
    act: (bloc) => bloc.add(const WatchConnectionStarted()),
    verify: (bloc) {
      expect(bloc.state.remembered, stored);
      expect(bloc.state.link, connected);
      expect(bloc.state.linkedName, 'Watch');
      verify(repository.reconnectLast).called(1);
    },
  );

  blocTest<WatchConnectionBloc, WatchConnectionState>(
    'follows the session phase while the link is up',
    setUp: () {
      when(
        () => repository.linkStates,
      ).thenAnswer((_) => Stream.value(connected));
      when(() => repository.sessionStates).thenAnswer(
        (_) => Stream.value(
          const WatchSessionState(phase: WatchSessionPhase.handshaking),
        ),
      );
    },
    build: build,
    act: (bloc) => bloc.add(const WatchConnectionStarted()),
    verify: (bloc) {
      expect(bloc.state.session.phase, WatchSessionPhase.handshaking);
      expect(bloc.state.showsSession, isTrue);
      expect(bloc.state.isBusy, isTrue);
    },
  );

  blocTest<WatchConnectionBloc, WatchConnectionState>(
    'a scan shows the devices and ends when the stream closes',
    setUp: () => when(
      () => repository.startScan(timeout: ScanForWatchesUseCase.timeout),
    ).thenAnswer((_) async => Right(Stream.value([watch]))),
    build: build,
    act: (bloc) => bloc.add(const WatchScanStarted()),
    expect: () => const [
      WatchConnectionState(isScanning: true),
      WatchConnectionState(isScanning: true, watches: [watch]),
      WatchConnectionState(watches: [watch]),
    ],
  );

  blocTest<WatchConnectionBloc, WatchConnectionState>(
    'a scan that cannot start reports the failed action',
    setUp: () => when(
      () => repository.startScan(timeout: ScanForWatchesUseCase.timeout),
    ).thenAnswer((_) async => const Left(failure)),
    build: build,
    act: (bloc) => bloc.add(const WatchScanStarted()),
    expect: () => const [
      WatchConnectionState(isScanning: true),
      WatchConnectionState(
        failedAction: WatchConnectionAction.scan,
        failure: failure,
      ),
    ],
  );

  blocTest<WatchConnectionBloc, WatchConnectionState>(
    'connect reloads the remembered watch',
    setUp: () => when(
      () => repository.connect(id: 'id', name: 'Watch'),
    ).thenAnswer((_) async => const Right(null)),
    build: build,
    act: (bloc) =>
        bloc.add(const WatchConnectRequested(id: 'id', name: 'Watch')),
    expect: () => const [
      WatchConnectionState(),
      WatchConnectionState(remembered: stored),
    ],
  );

  blocTest<WatchConnectionBloc, WatchConnectionState>(
    'a failed connect reports the failed action',
    setUp: () => when(
      () => repository.connect(id: 'id', name: 'Watch'),
    ).thenAnswer((_) async => const Left(failure)),
    build: build,
    act: (bloc) =>
        bloc.add(const WatchConnectRequested(id: 'id', name: 'Watch')),
    expect: () => const [
      WatchConnectionState(),
      WatchConnectionState(
        failedAction: WatchConnectionAction.connect,
        failure: failure,
      ),
    ],
  );

  blocTest<WatchConnectionBloc, WatchConnectionState>(
    'disconnect forwards to the repository',
    build: build,
    act: (bloc) => bloc.add(const WatchDisconnectRequested()),
    verify: (_) => verify(repository.disconnect).called(1),
  );

  blocTest<WatchConnectionBloc, WatchConnectionState>(
    'stopping an idle scan does nothing',
    build: build,
    act: (bloc) => bloc.add(const WatchScanStopped()),
    expect: () => const <WatchConnectionState>[],
    verify: (_) => verifyNever(repository.stopScan),
  );
}
