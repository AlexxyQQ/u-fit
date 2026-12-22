import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_link_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_link_status.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/camera_remote/domain/usecases/observe_shutter_use_case.dart';
import 'package:ultima_companion/features/camera_remote/domain/usecases/save_photo_use_case.dart';
import 'package:ultima_companion/features/camera_remote/domain/usecases/set_watch_camera_view_use_case.dart';
import 'package:ultima_companion/features/camera_remote/presentation/bloc/camera_remote_cubit.dart';
import 'package:ultima_companion/features/camera_remote/presentation/views/screens/camera_remote_screen.dart';
import 'package:ultima_companion/features/watch_connection/domain/entities/remembered_watch.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';

import '../../helpers/dashboard_harness.dart';
import '../../helpers/test_app.dart';

class _Observe extends Mock implements ObserveShutterUseCase {}

class _SetView extends Mock implements SetWatchCameraViewUseCase {}

class _Save extends Mock implements SavePhotoUseCase {}

void main() {
  setUpAll(loadTestTranslations);

  const remembered = RememberedWatch(
    id: 'AA:BB',
    name: 'E500',
    autoReconnect: true,
  );
  const offline = WatchConnectionState(remembered: remembered);
  const ready = WatchConnectionState(
    link: WatchLinkState(status: WatchLinkStatus.connected, deviceId: 'AA:BB'),
    session: WatchSessionState(phase: WatchSessionPhase.ready),
    remembered: remembered,
  );

  Future<_SetView> pump(
    WidgetTester tester, {
    required WatchConnectionState connection,
    List<WatchConnectionState> then = const [],
    void Function(CameraRemoteCubit cubit)? after,
  }) async {
    final watch = DashboardWatch();
    whenListen(watch, Stream.fromIterable(then), initialState: connection);
    final observe = _Observe();
    final setView = _SetView();
    when(observe.call).thenAnswer((_) => const Stream.empty());
    when(
      () => setView(open: any(named: 'open')),
    ).thenAnswer((_) async => const Right(null));
    final save = _Save();
    when(
      () => save(path: any(named: 'path')),
    ).thenAnswer((_) async => const Right(null));
    final cubit = CameraRemoteCubit(
      observeShutter: observe,
      setWatchView: setView,
      savePhoto: save,
    );
    unawaited(cubit.start());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<WatchConnectionBloc>.value(value: watch),
            BlocProvider<CameraRemoteCubit>.value(value: cubit),
          ],
          child: const CameraRemoteScreen(),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    after?.call(cubit);
    await tester.pump();
    return setView;
  }

  testWidgets('offline shows the banner and disables the shutter', (
    tester,
  ) async {
    await pump(tester, connection: offline);

    expect(find.text('Camera remote'), findsOneWidget);
    expect(
      find.textContaining('Connect it to use it as a shutter.'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('The shutter works once the watch is connected.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('camera_remote_link_off')), findsOneWidget);
    expect(find.byKey(const Key('camera_remote_unavailable')), findsOneWidget);
    final shutter = tester.widget<FilledButton>(
      find.byKey(const Key('camera_remote_shutter')),
    );
    expect(shutter.onPressed, isNull);
  });

  testWidgets('connected hides the banner and shows the watch hint', (
    tester,
  ) async {
    await pump(tester, connection: ready);

    expect(
      find.textContaining('Connect it to use it as a shutter.'),
      findsNothing,
    );
    expect(
      find.bySemanticsLabel('Tap the shutter on the watch to take a photo.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('camera_remote_link_off')), findsNothing);
    expect(find.byKey(const Key('camera_remote_saved')), findsNothing);
  });

  testWidgets('a saved photo is ticked', (tester) async {
    await pump(
      tester,
      connection: ready,
      after: (cubit) {
        unawaited(cubit.save(path: 'photo.jpg'));
      },
    );

    expect(find.byKey(const Key('camera_remote_saved')), findsOneWidget);
    expect(
      find.bySemanticsLabel('Photo saved to your gallery.'),
      findsOneWidget,
    );
  });

  testWidgets('a photo that could not be saved says so on screen', (
    tester,
  ) async {
    await pump(
      tester,
      connection: ready,
      after: (cubit) {
        unawaited(cubit.save(path: null));
      },
    );

    expect(find.text('The photo could not be saved.'), findsOneWidget);
  });

  testWidgets('opens the watch shutter again when the watch connects', (
    tester,
  ) async {
    final setView = await pump(
      tester,
      connection: offline,
      then: const [ready],
    );
    await tester.pump();

    verify(() => setView(open: true)).called(2);
  });
}
