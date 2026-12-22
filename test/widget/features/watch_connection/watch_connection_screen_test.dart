import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/discovered_watch.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';
import 'package:ultima_companion/features/watch_connection/presentation/views/screens/watch_connection_screen.dart';

import '../../helpers/test_app.dart';

class _MockBloc extends MockBloc<WatchConnectionEvent, WatchConnectionState>
    implements WatchConnectionBloc {}

void main() {
  const watch = DiscoveredWatch(id: 'id', name: 'Watch', rssi: -50);

  setUpAll(loadTestTranslations);

  testWidgets('scans and connects to a tapped device', (tester) async {
    final bloc = _MockBloc();
    whenListen(
      bloc,
      const Stream<WatchConnectionState>.empty(),
      initialState: const WatchConnectionState(watches: [watch]),
    );
    await tester.pumpWidget(
      BlocProvider<WatchConnectionBloc>.value(
        value: bloc,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const WatchConnectionScreen(),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('watch_scan_button')));
    await tester.tap(find.byKey(const Key('watch_device_id')));

    verify(() => bloc.add(const WatchScanStarted())).called(1);
    verify(
      () => bloc.add(const WatchConnectRequested(id: 'id', name: 'Watch')),
    ).called(1);
  });
}
