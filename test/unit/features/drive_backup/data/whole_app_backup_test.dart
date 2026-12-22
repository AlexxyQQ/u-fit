import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/data/watch_write_breaker_impl.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/health_records.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_alarm.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_contact.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/sleep_stage.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/spot_kind.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_health_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_settings_protocol.dart';
import 'package:ultima_companion/features/app_settings/data/repositories/app_preferences_repository_impl.dart';
import 'package:ultima_companion/features/app_settings/domain/entities/app_preferences.dart';
import 'package:ultima_companion/features/drive_backup/domain/enums/drive_backup_trigger.dart';
import 'package:ultima_companion/features/health/data/repositories/health_repository_impl.dart';
import 'package:ultima_companion/features/permission/data/repositories/permission_skip_repository_impl.dart';
import 'package:ultima_companion/features/permission/domain/enums/app_permission.dart';
import 'package:ultima_companion/features/phone_events/data/data_sources/local/forwarding_settings_local_data_source_impl.dart';
import 'package:ultima_companion/features/phone_events/domain/entities/forwarding_settings.dart';
import 'package:ultima_companion/features/watch_faces/data/repositories/companion_face_slots_repository_impl.dart';
import 'package:ultima_companion/features/watch_faces/data/repositories/custom_face_drafts_repository_impl.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_background.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_settings/data/repositories/watch_settings_repository_impl.dart';
import 'package:ultima_companion/features/watch_settings/data/services/watch_write_queue.dart';

import '../../../../helpers/fake_watch_link.dart';
import '../../../../helpers/fake_watch_session.dart';
import '../helpers/drive_backup_device.dart';
import '../helpers/fake_drive_server.dart';

class _HealthProtocol extends Mock implements IWatchHealthProtocol {}

class _Watch extends Fake implements IWatchSettingsProtocol {
  _Watch({required this.seed});

  final int seed;
  late final Map<WatchOption, List<int>> options = {
    for (final option in WatchOption.values) option: [seed, option.index],
    WatchOption.heartRateInterval: [seed],
  };
  late int language = seed;
  late int stepGoal = seed;
  late int units = seed;
  late int timeFormat = seed;
  late int displayTime = seed;
  late List<WatchAlarm> alarms = [WatchAlarm(id: 1, hour: seed, minute: 30)];

  @override
  Future<List<int>> readOption({required WatchOption option}) async =>
      options[option]!;

  @override
  Future<List<int>> writeOption({
    required WatchOption option,
    required List<int> values,
  }) async => options[option] = values;

  @override
  Future<({int current, Set<int> supported})> readLanguage() async =>
      (current: language, supported: {0, 1, 2, 3});

  @override
  Future<({int current, Set<int> supported})> setLanguage({
    required int value,
  }) async {
    language = value;
    return readLanguage();
  }

  @override
  Future<int> readStepGoal() async => stepGoal;

  @override
  Future<int> setStepGoal({required int steps}) async => stepGoal = steps;

  @override
  Future<int> readUnits() async => units;

  @override
  Future<int> setUnits({required int value}) async => units = value;

  @override
  Future<int> readTimeFormat() async => timeFormat;

  @override
  Future<int> setTimeFormat({required int value}) async => timeFormat = value;

  @override
  Future<int> readDisplayTime() async => displayTime;

  @override
  Future<int> setDisplayTime({required int seconds}) async =>
      displayTime = seconds;

  @override
  Future<List<WatchAlarm>> readAlarms() async => alarms;

  @override
  Future<List<WatchAlarm>> saveAlarm({required WatchAlarm alarm}) async =>
      alarms = [...alarms.where((a) => a.id != alarm.id), alarm];

  @override
  Future<void> saveContact({required WatchContact contact}) async {}
}

T _value<T>(Either<Failure, T> result) =>
    result.getOrElse((failure) => fail('$failure'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  const faces = CompanionFaceSlotsRepositoryImpl();
  late FakeDriveServer server;
  late DriveBackupDevice phone;
  late DriveBackupDevice other;
  late Directory support;

  setUp(() {
    server = FakeDriveServer();
    phone = DriveBackupDevice(server: server);
    other = DriveBackupDevice(server: server);
    support = phone.directory;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => support.path);
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await phone.dispose();
    await other.dispose();
  });

  HealthRepositoryImpl health({
    required DriveBackupDevice device,
    IWatchHealthProtocol? protocol,
  }) => HealthRepositoryImpl(
    protocol: protocol ?? _HealthProtocol(),
    preferences: device.preferences,
  );

  WatchSettingsRepositoryImpl settings({
    required DriveBackupDevice device,
    required _Watch watch,
  }) {
    final session = FakeWatchSession(ready: false);
    return WatchSettingsRepositoryImpl(
      protocol: watch,
      health: health(device: device),
      store: device.preferences,
      writeQueue: WatchWriteQueue(
        session: session,
        breaker: WatchWriteBreakerImpl(
          transport: FakeWatchLink(session: session),
          preferences: device.preferences,
        ),
      ),
    );
  }

  Future<void> moveToOtherPhone() async {
    _value(await phone.repository.connect());
    _value(await phone.repository.backup(trigger: DriveBackupTrigger.manual));
    _value(await other.repository.connect());
    _value(await other.repository.restore());
    support = other.directory;
  }

  test('health days come back with every reading', () async {
    final protocol = _HealthProtocol();
    final today = DateTime.now();
    final time = DateTime(today.year, today.month, today.day);
    when(
      () => protocol.readActivity(daysAgo: any(named: 'daysAgo')),
    ).thenAnswer(
      (_) async =>
          const ActivityTotals(steps: 900, distanceMeters: 700, calories: 50),
    );
    when(() => protocol.readSleep(daysAgo: any(named: 'daysAgo'))).thenAnswer(
      (_) async => [
        for (final stage in SleepStage.values)
          SleepSegment(stage: stage, start: 60 * stage.index, minutes: 60),
      ],
    );
    when(
      () => protocol.readHeartRate(daysAgo: any(named: 'daysAgo')),
    ).thenAnswer((_) async => [60, 0, 90]);
    when(
      () => protocol.readStress(daysAgo: any(named: 'daysAgo')),
    ).thenAnswer((_) async => [30, 40]);
    for (final kind in SpotKind.values) {
      when(() => protocol.readSpot(kind: kind)).thenAnswer(
        (_) async => [SpotReading(time: time, value: 97, second: 70)],
      );
    }
    final synced = _value(
      await health(device: phone, protocol: protocol).sync(),
    );

    await moveToOtherPhone();

    final restored = health(device: other).readSaved();
    expect(restored, health(device: phone).readSaved());
    expect(restored, hasLength(synced.length));
    expect(restored.first.props, isNot(contains(null)));
    expect(restored.first.heartReadings, hasLength(3));
    expect(restored.first.stressReadings, hasLength(2));
    expect(restored.first.oxygenReadings, hasLength(1));
    expect(restored.first.pressureReadings.single.second, 70);
  });

  test('user details, contacts and all watch settings come back', () async {
    final watch = _Watch(seed: 1);
    final repository = settings(device: phone, watch: watch);
    _value(await repository.checkSavedSettings());
    const contact = WatchContact(id: 1, name: 'Home', number: '123');
    const alarm = WatchAlarm(id: 2, hour: 7, minute: 15, days: 3);
    _value(
      await repository.setOption(
        option: WatchOption.profile,
        values: [180, 80, 40, 1],
      ),
    );
    _value(await repository.saveContact(contact: contact));
    _value(await repository.saveAlarm(alarm: alarm));
    _value(await repository.setLanguage(value: 3));
    _value(await repository.setDisplayTime(seconds: 15));

    await moveToOtherPhone();

    final blank = _Watch(seed: 0)..alarms = [];
    final restored = settings(device: other, watch: blank);
    expect(_value(await restored.readOption(option: WatchOption.profile)), [
      180,
      80,
      40,
      1,
    ]);
    expect(_value(await restored.readContacts()), [contact]);
    expect(_value(await restored.restoreSavedSettings()).failed, 0);
    expect(blank.options, {
      ...watch.options,
      WatchOption.profile: [180, 80, 40, 1],
    });
    expect(blank.language, 3);
    expect(blank.displayTime, 15);
    expect(blank.stepGoal, 1);
    expect(blank.units, 1);
    expect(blank.timeFormat, 1);
    expect(blank.alarms, [...watch.alarms, alarm]);
  });

  test('watch faces come back with their photo and package', () async {
    final design = const FaceDesign(name: 'Mine').copyWith(
      background: FaceBackground(
        photo: Uint8List.fromList(List.generate(256, (i) => i)),
      ),
    );
    _value(
      await faces.saveDesign(
        slot: 4,
        design: design,
        bytes: Uint8List.fromList([4, 5, 6]),
        faceId: 104,
      ),
    );
    const drafts = '[{"name":"Draft","photo":"AAEC"}]';
    _value(
      await CustomFaceDraftsRepositoryImpl(
        store: phone.preferences,
      ).save(json: drafts),
    );

    await moveToOtherPhone();

    final slot = _value(await faces.load()).single;
    expect(slot.slot, 4);
    expect(slot.faceId, 104);
    expect(slot.bytes, [4, 5, 6]);
    expect(slot.design!.name, 'Mine');
    expect(slot.design!.background.photo, design.background.photo);
    expect(
      _value(
        await CustomFaceDraftsRepositoryImpl(store: other.preferences).load(),
      ),
      drafts,
    );
  });

  test('app preferences and forwarding choices come back', () async {
    final app = AppPreferencesRepositoryImpl(store: phone.preferences);
    _value(await app.setLocaleTag(localeTag: 'ne-NP'));
    _value(await app.setSeedColor(argb: 0xff10d48e));
    _value(await app.setHasOnboarded(value: true));
    _value(await app.setSoundOn(value: false));
    const forwarding = ForwardingSettings(
      forwardNotifications: false,
      forwardCalls: false,
      hideMessageText: true,
      apps: {'com.chat': 'Chat'},
      mutedApps: {'com.chat'},
    );
    await ForwardingSettingsLocalDataSourceImpl(
      store: phone.preferences,
    ).write(settings: forwarding);
    for (final permission in AppPermission.values) {
      _value(
        await PermissionSkipRepositoryImpl(
          prefs: phone.preferences,
        ).markSkipped(permission: permission),
      );
    }
    phone.preferences.values.addAll({
      'weather.city': 'Kathmandu',
      'weather.auto': false,
      'weather.interval': 'hour',
      'weather.source': 'city',
    });

    await moveToOtherPhone();

    expect(
      AppPreferencesRepositoryImpl(store: other.preferences).read(),
      const AppPreferences(
        seedColor: 0xff10d48e,
        localeTag: 'ne-NP',
        hasOnboarded: true,
        soundOn: false,
      ),
    );
    expect(
      ForwardingSettingsLocalDataSourceImpl(store: other.preferences).read(),
      forwarding,
    );
    for (final entry in phone.preferences.values.entries) {
      if (!entry.key.startsWith('drive_backup.')) {
        expect(other.preferences.values[entry.key], entry.value);
      }
    }
  });
}
