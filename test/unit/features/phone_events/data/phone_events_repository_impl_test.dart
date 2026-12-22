import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/enums/failure_type.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/call_monitor.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/notification_capture.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/phone_controls.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_session.dart';
import 'package:ultima_companion/features/phone_events/data/data_sources/local/forwarding_settings_local_data_source_impl.dart';
import 'package:ultima_companion/features/phone_events/data/repositories/phone_events_repository_impl.dart';
import 'package:ultima_companion/features/phone_events/domain/entities/forwarding_settings.dart';

import '../../../../helpers/in_memory_preferences_store.dart';

class _MockNotificationCapture extends Mock implements INotificationCapture {}

class _MockCallMonitor extends Mock implements ICallMonitor {}

class _MockSession extends Mock implements IWatchSession {}

class _MockProtocol extends Mock implements IWatchProtocol {}

class _MockControls extends Mock implements IPhoneControls {}

void main() {
  late _MockCallMonitor calls;
  late PhoneEventsRepositoryImpl repository;

  setUp(() {
    calls = _MockCallMonitor();
    repository = PhoneEventsRepositoryImpl(
      notificationCapture: _MockNotificationCapture(),
      callMonitor: calls,
      session: _MockSession(),
      protocol: _MockProtocol(),
      controls: _MockControls(),
      local: ForwardingSettingsLocalDataSourceImpl(
        store: InMemoryPreferencesStore(),
      ),
    );
  });

  test('forwarding defaults on and persists changes', () async {
    expect(repository.readSettings(), const ForwardingSettings());

    await repository.saveSettings(
      settings: const ForwardingSettings(forwardCalls: false),
    );

    expect(
      repository.readSettings(),
      const ForwardingSettings(forwardCalls: false),
    );
  });

  test('a call the OS refuses to end is a permission failure', () async {
    when(calls.endCall).thenAnswer((_) async => false);

    final result = await repository.endPhoneCall();

    expect(result.getLeft().toNullable()?.type, FailureType.permission);
  });
}
