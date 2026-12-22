part of 'phone_events_bloc.dart';

final class PhoneEventsState extends Equatable {
  const PhoneEventsState({
    this.settings = const ForwardingSettings(),
    this.entries = const [],
    this.hasNotificationAccess = false,
    this.ringing,
    this.isInCall = false,
    this.rejectedByWatch = false,
    this.watchShowsCall = false,
    this.failure,
  });

  static const int historyLimit = 50;
  static const Duration repeatWindow = Duration(seconds: 5);

  final ForwardingSettings settings;
  final List<PhoneEventEntry> entries;
  final bool hasNotificationAccess;
  final PhoneCall? ringing;
  final bool isInCall;
  final bool rejectedByWatch;
  final bool watchShowsCall;
  final Failure? failure;

  String? get errorMessage => failure?.displayText;

  bool get forwardsMessages =>
      settings.forwardNotifications && hasNotificationAccess;

  String forwardingSummary({required bool canForwardCalls}) {
    final messages = settings.forwardNotifications && hasNotificationAccess;
    final calls = settings.forwardCalls && canForwardCalls;
    return (messages && calls
            ? LocaleKeys.features_onboarding_review_forwardBoth
            : messages
            ? LocaleKeys.features_onboarding_review_forwardMessages
            : calls
            ? LocaleKeys.features_onboarding_review_forwardCalls
            : LocaleKeys.features_onboarding_review_forwardOff)
        .tr();
  }

  bool isRepeat({required CapturedNotification notification}) => entries.any(
    (entry) =>
        entry.kind == PhoneEventKind.notification &&
        entry.appName == notification.appName &&
        entry.body == notification.text &&
        (notification.title.isEmpty || entry.title == notification.title) &&
        notification.postedAt.difference(entry.at).abs() < repeatWindow,
  );

  bool isSameRinging({required PhoneCall call}) =>
      ringing != null &&
      (call.number == null || call.number == ringing?.number);

  PhoneEventsState record({
    required PhoneEventEntry entry,
    bool replacesLatestCall = false,
  }) {
    final history = [...entries];
    if (replacesLatestCall) {
      final index = history.indexWhere((e) => e.kind == PhoneEventKind.call);
      if (index >= 0) {
        history.removeAt(index);
      }
    }
    return copyWith(entries: [entry, ...history].take(historyLimit).toList());
  }

  PhoneEventsState copyWith({
    ForwardingSettings? settings,
    List<PhoneEventEntry>? entries,
    bool? hasNotificationAccess,
    PhoneCall? Function()? ringing,
    bool? isInCall,
    bool? rejectedByWatch,
    bool? watchShowsCall,
    Failure? Function()? failure,
  }) => PhoneEventsState(
    settings: settings ?? this.settings,
    entries: entries ?? this.entries,
    hasNotificationAccess: hasNotificationAccess ?? this.hasNotificationAccess,
    ringing: ringing != null ? ringing() : this.ringing,
    isInCall: isInCall ?? this.isInCall,
    rejectedByWatch: rejectedByWatch ?? this.rejectedByWatch,
    watchShowsCall: watchShowsCall ?? this.watchShowsCall,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    settings,
    entries,
    hasNotificationAccess,
    ringing,
    isInCall,
    rejectedByWatch,
    watchShowsCall,
    failure,
  ];
}
