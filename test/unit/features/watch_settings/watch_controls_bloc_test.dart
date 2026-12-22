import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_alarm.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_contact.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/entities/watch_sync_status.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/delete_alarm_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/delete_contact_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/find_watch_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/observe_watch_sync_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_alarms_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_contacts_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/retry_watch_writes_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/save_alarm_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/save_contact_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/set_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_controls_bloc.dart';

class _Session extends Mock implements ObserveWatchSessionUseCase {}

class _Sync extends Mock implements ObserveWatchSyncUseCase {}

class _Retry extends Mock implements RetryWatchWritesUseCase {}

class _ReadOption extends Mock implements ReadWatchOptionUseCase {}

class _SetOption extends Mock implements SetWatchOptionUseCase {}

class _ReadAlarms extends Mock implements ReadAlarmsUseCase {}

class _SaveAlarm extends Mock implements SaveAlarmUseCase {}

class _DeleteAlarm extends Mock implements DeleteAlarmUseCase {}

class _ReadContacts extends Mock implements ReadContactsUseCase {}

class _SaveContact extends Mock implements SaveContactUseCase {}

class _DeleteContact extends Mock implements DeleteContactUseCase {}

class _Find extends Mock implements FindWatchUseCase {}

void main() {
  late StreamController<WatchSessionState> session;
  late StreamController<WatchSyncStatus> sync;
  late _ReadOption readOption;
  late _SetOption setOption;
  late _ReadAlarms readAlarms;
  late _SaveAlarm saveAlarm;
  late _DeleteAlarm deleteAlarm;
  late _DeleteContact deleteContact;
  late _ReadContacts readContacts;
  late _SaveContact saveContact;
  late WatchControlsBloc bloc;

  const ready = WatchSessionState(phase: WatchSessionPhase.ready);
  const alarm = WatchAlarm(id: 1, hour: 6, minute: 30);

  setUpAll(() {
    registerFallbackValue(WatchOption.profile);
    registerFallbackValue(alarm);
    registerFallbackValue(const WatchContact(id: 0, name: '', number: ''));
  });

  setUp(() {
    session = StreamController<WatchSessionState>();
    sync = StreamController<WatchSyncStatus>();
    final observeSession = _Session();
    final observeSync = _Sync();
    when(observeSession.call).thenAnswer((_) => session.stream);
    when(observeSync.call).thenAnswer((_) => sync.stream);
    readOption = _ReadOption();
    setOption = _SetOption();
    readAlarms = _ReadAlarms();
    saveAlarm = _SaveAlarm();
    deleteAlarm = _DeleteAlarm();
    readContacts = _ReadContacts();
    saveContact = _SaveContact();
    deleteContact = _DeleteContact();
    when(
      () => deleteAlarm(id: any(named: 'id')),
    ).thenAnswer((_) async => right(null));
    when(
      () => deleteContact(id: any(named: 'id')),
    ).thenAnswer((_) async => right(const <WatchContact>[]));
    when(readContacts.call).thenAnswer((_) async => right(const []));
    when(readAlarms.call).thenAnswer((_) async => right(const []));
    when(
      () => readOption(option: any(named: 'option')),
    ).thenAnswer((_) async => left(const Failure.unknown()));
    when(
      () => setOption(
        option: any(named: 'option'),
        values: any(named: 'values'),
      ),
    ).thenAnswer((_) async => right(const <int>[]));
    when(
      () => saveAlarm(alarm: any(named: 'alarm')),
    ).thenAnswer((_) async => right(null));
    when(
      () => saveContact(contact: any(named: 'contact')),
    ).thenAnswer((_) async => right(const <WatchContact>[]));
    bloc = WatchControlsBloc(
      observeSession: observeSession,
      observeSync: observeSync,
      retry: _Retry(),
      readOption: readOption,
      setOption: setOption,
      readAlarms: readAlarms,
      saveAlarm: saveAlarm,
      deleteAlarm: deleteAlarm,
      readContacts: readContacts,
      saveContact: saveContact,
      deleteContact: deleteContact,
      findWatch: _Find(),
    )..add(const WatchControlsStarted());
  });

  tearDown(() async {
    await bloc.close();
    await session.close();
    await sync.close();
  });

  Future<void> connect() async {
    session.add(ready);
    await pumpEventQueue();
  }

  test('shows an option change before the save has finished', () async {
    await connect();
    final saved = Completer<Either<Failure, List<int>>>();
    when(
      () => setOption(
        option: WatchOption.raiseToWake,
        values: any(named: 'values'),
      ),
    ).thenAnswer((_) => saved.future);

    bloc.add(
      const WatchControlsOptionChanged(
        option: WatchOption.raiseToWake,
        values: [1],
      ),
    );
    await pumpEventQueue();

    expect(bloc.state.options[WatchOption.raiseToWake], [1]);
    expect(saved.isCompleted, isFalse);
    expect(bloc.state.canAct, isTrue);
    saved.complete(right(const [1]));
  });

  test('other settings stay usable while an earlier one is saving', () async {
    await connect();
    final saved = Completer<Either<Failure, List<int>>>();
    when(
      () => setOption(
        option: WatchOption.raiseToWake,
        values: any(named: 'values'),
      ),
    ).thenAnswer((_) => saved.future);

    bloc
      ..add(
        const WatchControlsOptionChanged(
          option: WatchOption.raiseToWake,
          values: [1],
        ),
      )
      ..add(
        const WatchControlsOptionChanged(
          option: WatchOption.powerSaving,
          values: [1],
        ),
      );
    await pumpEventQueue();

    expect(bloc.state.options[WatchOption.powerSaving], [1]);
    expect(bloc.state.canAct, isTrue);
    saved.complete(right(const [1]));
  });

  test('shows alarms and contacts changes before the save', () async {
    await connect();
    final saved = Completer<Either<Failure, void>>();
    when(
      () => saveAlarm(alarm: any(named: 'alarm')),
    ).thenAnswer((_) => saved.future);
    final contactSaved = Completer<Either<Failure, List<WatchContact>>>();
    when(
      () => saveContact(contact: any(named: 'contact')),
    ).thenAnswer((_) => contactSaved.future);
    const mum = WatchContact(id: 1, name: 'Mum', number: '123');

    bloc
      ..add(const WatchControlsAlarmSaved(alarm))
      ..add(const WatchControlsContactSaved(mum));
    await pumpEventQueue();

    expect(bloc.state.alarms, [alarm]);
    expect(bloc.state.contacts, [mum]);

    bloc
      ..add(const WatchControlsAlarmDeleted(1))
      ..add(const WatchControlsContactDeleted(1));
    await pumpEventQueue();

    expect(bloc.state.alarms, isEmpty);
    expect(bloc.state.contacts, isEmpty);
    saved.complete(right(null));
    contactSaved.complete(right(const []));
  });

  test('saves changes to one setting in the order they were made', () async {
    await connect();
    final first = Completer<Either<Failure, List<int>>>();
    var calls = 0;
    final seen = <List<int>>[];
    when(
      () => setOption(
        option: WatchOption.raiseToWake,
        values: any(named: 'values'),
      ),
    ).thenAnswer((invocation) {
      seen.add(invocation.namedArguments[#values] as List<int>);
      calls++;
      return calls == 1 ? first.future : Future.value(right(const [0]));
    });

    for (final value in [1, 0]) {
      bloc.add(
        WatchControlsOptionChanged(
          option: WatchOption.raiseToWake,
          values: [value],
        ),
      );
    }
    await pumpEventQueue();
    expect(seen, [
      [1],
    ]);
    expect(bloc.state.options[WatchOption.raiseToWake], [0]);

    first.complete(right(const [1]));
    await pumpEventQueue();

    expect(seen, [
      [1],
      [0],
    ]);
  });

  test('reports how many changes are waiting and which failed', () async {
    await connect();

    sync.add(
      const WatchSyncStatus(
        pending: {'o.raiseToWake', 'alarm.1', 'stepGoal'},
        failed: {'contact.2'},
      ),
    );
    await pumpEventQueue();

    expect(bloc.state.pendingCount, 2);
    expect(bloc.state.failedKeys, {'contact.2'});
    expect(bloc.state.isSyncing, isTrue);
    expect(bloc.state.hasUnsent, isTrue);
  });

  test('a refresh does not overwrite a change still waiting', () async {
    when(
      () => readOption(option: WatchOption.raiseToWake),
    ).thenAnswer((_) async => right(const [0]));
    when(
      () => readOption(option: WatchOption.powerSaving),
    ).thenAnswer((_) async => right(const [0]));
    when(readAlarms.call).thenAnswer(
      (_) async => right(const [WatchAlarm(id: 1, hour: 1, minute: 1)]),
    );
    sync.add(const WatchSyncStatus(pending: {'o.raiseToWake', 'alarm.1'}));
    await pumpEventQueue();
    bloc
      ..add(
        const WatchControlsOptionChanged(
          option: WatchOption.raiseToWake,
          values: [1],
        ),
      )
      ..add(const WatchControlsAlarmSaved(alarm));
    await pumpEventQueue();

    await connect();

    expect(bloc.state.options[WatchOption.raiseToWake], [1]);
    expect(bloc.state.alarms, [alarm]);
    // What nothing is waiting on takes the watch's value.
    expect(bloc.state.options[WatchOption.powerSaving], [0]);
  });

  test('a refresh takes the watch value when nothing is waiting', () async {
    await connect();
    bloc.add(
      const WatchControlsOptionChanged(
        option: WatchOption.raiseToWake,
        values: [1],
      ),
    );
    await pumpEventQueue();
    when(
      () => readOption(option: WatchOption.raiseToWake),
    ).thenAnswer((_) async => right(const [0]));

    bloc.add(const WatchControlsRefreshed());
    await pumpEventQueue();

    expect(bloc.state.options[WatchOption.raiseToWake], [0]);
  });

  test('a change made while a read is on the way wins over the read', () async {
    final read = Completer<Either<Failure, List<int>>>();
    when(
      () => readOption(option: WatchOption.raiseToWake),
    ).thenAnswer((_) => read.future);
    await connect();

    bloc.add(
      const WatchControlsOptionChanged(
        option: WatchOption.raiseToWake,
        values: [1],
      ),
    );
    await pumpEventQueue();
    read.complete(right(const [0]));
    await pumpEventQueue();

    expect(bloc.state.options[WatchOption.raiseToWake], [1]);
  });

  test('keeps the values shown while the watch is away', () async {
    await connect();
    bloc.add(
      const WatchControlsOptionChanged(
        option: WatchOption.raiseToWake,
        values: [1],
      ),
    );
    await pumpEventQueue();

    session.add(const WatchSessionState());
    await pumpEventQueue();

    expect(bloc.state.ready, isFalse);
    expect(bloc.state.options[WatchOption.raiseToWake], [1]);
  });

  test('a failed save on the phone is flagged but keeps the value', () async {
    await connect();
    when(
      () => setOption(
        option: WatchOption.raiseToWake,
        values: any(named: 'values'),
      ),
    ).thenAnswer((_) async => left(const Failure.unknown()));

    bloc.add(
      const WatchControlsOptionChanged(
        option: WatchOption.raiseToWake,
        values: [1],
      ),
    );
    await pumpEventQueue();

    expect(bloc.state.failed, isTrue);
    expect(bloc.state.options[WatchOption.raiseToWake], [1]);
  });
}
