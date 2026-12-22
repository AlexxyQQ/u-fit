part of 'watch_test_bloc.dart';

class WatchTestState extends Equatable {
  const WatchTestState({
    this.session = const WatchSessionState(),
    this.app = TestAppKind.whatsApp,
    this.isSending = false,
    this.isRinging = false,
    this.outcome,
    this.outcomeCount = 0,
  });

  final WatchSessionState session;
  final TestAppKind app;
  final bool isSending;
  final bool isRinging;
  final WatchTestOutcome? outcome;
  final int outcomeCount;

  bool get canSend => session.phase.isReady && !isSending;

  WatchTestState copyWith({
    WatchSessionState? session,
    TestAppKind? app,
    bool? isSending,
    bool? isRinging,
  }) => WatchTestState(
    session: session ?? this.session,
    app: app ?? this.app,
    isSending: isSending ?? this.isSending,
    isRinging: isRinging ?? this.isRinging,
    outcome: outcome,
    outcomeCount: outcomeCount,
  );

  WatchTestState finished({
    required WatchTestOutcome result,
    bool? isRinging,
  }) => WatchTestState(
    session: session,
    app: app,
    isRinging: isRinging ?? this.isRinging,
    outcome: result,
    outcomeCount: outcomeCount + 1,
  );

  @override
  List<Object?> get props => [
    session,
    app,
    isSending,
    isRinging,
    outcome,
    outcomeCount,
  ];
}
