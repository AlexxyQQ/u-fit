import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_frame.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_session.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_watch_settings_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';

class _Session extends Fake implements MoYoungSession {
  int goal = 10000;
  int generation = 1;
  bool apply = true;
  int displayTime = 5;
  int timeFormat = 0;
  int units = 0;
  int language = 0;
  final writes = <MoYoungFrame>[];
  @override
  int get connectionGeneration => generation;
  @override
  void requireReady() {}
  @override
  Future<void> send({
    required int command,
    List<int> payload = const [],
    int? chunk,
  }) async {
    writes.add(MoYoungFrame(command: command, payload: payload));
    if (apply && command == 0x16) {
      goal = (payload[2] << 8) | payload[3];
    }
    if (apply && command == 0x7d) {
      displayTime = payload.single;
    }
    if (apply && command == 0x17) {
      timeFormat = payload.single;
    }
    if (apply && command == 0x1b) {
      language = payload.single;
    }
    if (apply && command == 0x1a) {
      units = payload.single;
    }
  }

  @override
  Future<MoYoungFrame> request({
    required int command,
    required bool Function(MoYoungFrame frame) matches,
    List<int> payload = const [],
    Duration timeout = MoYoungSession.replyTimeout,
    int? chunk,
  }) async {
    final reply = MoYoungFrame(
      command: command,
      payload: switch (command) {
        0x26 => [goal & 255, goal >> 8, 0, 0],
        0x2b => [language, 0x3e, 0x58, 0x7d, 0xf7, 0, 0, 0, 0],
        0x8d => [displayTime, 0],
        0x27 => [timeFormat],
        0x2a => [units],
        0x87 => [1, 1, 9, 0, 8, 60, 3],
        _ => [],
      },
    );
    expect(matches(reply), isTrue);
    return reply;
  }
}

void main() {
  test('accepts the cups drunk count the watch reports itself', () async {
    final protocol = MoYoungWatchSettingsProtocol(session: _Session());
    expect(
      await protocol.writeOption(
        option: WatchOption.drinkWater,
        values: [1, 540, 8, 60, 0],
      ),
      [1, 540, 8, 60, 3],
    );
  });

  test('reads captured goal, language and display timeout replies', () async {
    final protocol = MoYoungWatchSettingsProtocol(session: _Session());
    expect(await protocol.readStepGoal(), 10000);
    final language = await protocol.readLanguage();
    expect(language.current, 0);
    expect(language.supported, containsAll([0, 1, 2, 5]));
    expect(language.supported, isNot(contains(3)));
    expect(await protocol.readDisplayTime(), 5);
  });
  test('only changes to languages advertised by the watch', () async {
    final session = _Session();
    final protocol = MoYoungWatchSettingsProtocol(session: session);
    await expectLater(
      protocol.setLanguage(value: 3),
      throwsA(isA<ValidationException>()),
    );
    expect(session.writes, isEmpty);
    expect((await protocol.setLanguage(value: 5)).current, 5);
    expect(
      session.writes.single,
      const MoYoungFrame(command: 0x1b, payload: [5]),
    );
  });
  test('writes big endian goal and verifies it on the watch', () async {
    final session = _Session();
    final protocol = MoYoungWatchSettingsProtocol(session: session);
    expect(await protocol.setStepGoal(steps: 12000), 12000);
    expect(
      session.writes.single,
      const MoYoungFrame(command: 0x16, payload: [0, 0, 0x2e, 0xe0]),
    );
  });
  test('fails when the watch does not confirm the new goal', () async {
    final session = _Session()..apply = false;
    final protocol = MoYoungWatchSettingsProtocol(session: session);
    await expectLater(
      protocol.setStepGoal(steps: 12000),
      throwsA(isA<UnknownException>()),
    );
  });
  test('rejects invalid goals before sending', () async {
    final session = _Session();
    final protocol = MoYoungWatchSettingsProtocol(session: session);
    await expectLater(
      protocol.setStepGoal(steps: 501),
      throwsA(isA<ValidationException>()),
    );
    expect(session.writes, isEmpty);
  });
  test('rejects truncated goal replies', () {
    expect(
      () => MoYoungWatchSettingsProtocol.parseStepGoal(payload: [1]),
      throwsA(isA<ParseException>()),
    );
  });
  test('verifies supported display timeout writes', () async {
    final session = _Session();
    final protocol = MoYoungWatchSettingsProtocol(session: session);
    expect(await protocol.setDisplayTime(seconds: 15), 15);
    expect(
      session.writes.single,
      const MoYoungFrame(command: 0x7d, payload: [15]),
    );
    await expectLater(
      protocol.setDisplayTime(seconds: 255),
      throwsA(isA<ValidationException>()),
    );
  });
  test('rejects an ambiguous goal reply variant', () {
    expect(
      () => MoYoungWatchSettingsProtocol.parseStepGoal(payload: [0, 1, 2, 3]),
      throwsA(isA<ParseException>()),
    );
  });
  test('verifies time format and unit changes', () async {
    final session = _Session();
    final protocol = MoYoungWatchSettingsProtocol(session: session);
    expect(await protocol.setTimeFormat(value: 1), 1);
    expect(await protocol.setUnits(value: 1), 1);
    expect(session.writes, [
      const MoYoungFrame(command: 0x17, payload: [1]),
      const MoYoungFrame(command: 0x1a, payload: [1]),
    ]);
    session.apply = false;
    await expectLater(
      protocol.setUnits(value: 0),
      throwsA(isA<UnknownException>()),
    );
  });
  test('rejects unknown binary settings', () async {
    final session = _Session()..timeFormat = 2;
    final protocol = MoYoungWatchSettingsProtocol(session: session);
    await expectLater(
      protocol.readTimeFormat(),
      throwsA(isA<ParseException>()),
    );
    await expectLater(
      protocol.setUnits(value: 2),
      throwsA(isA<ValidationException>()),
    );
  });
}
