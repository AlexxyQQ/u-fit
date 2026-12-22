part of 'watch_dashboard_cubit.dart';

final class WatchDashboardState extends Equatable {
  const WatchDashboardState({
    this.days = const [],
    this.stepGoal,
    this.calorieGoal,
    this.syncing = false,
    this.syncedAt,
    this.notice,
    this.noticeCount = 0,
    this.settingsDiffer = 0,
    this.face,
    this.faceFailed = false,
  });

  final ActiveWatchFace? face;
  final bool faceFailed;
  final List<HealthDay> days;
  final int? stepGoal;
  final int? calorieGoal;
  final bool syncing;
  final DateTime? syncedAt;
  final DashboardNotice? notice;
  final int noticeCount;

  /// Saved settings the watch does not hold.
  final int settingsDiffer;

  HealthDay? dayOf({required DateTime date}) => days
      .where(
        (day) =>
            day.date.year == date.year &&
            day.date.month == date.month &&
            day.date.day == date.day,
      )
      .firstOrNull;

  String syncedText({
    required DateTime now,
    required bool connected,
    required String locale,
  }) {
    final read = syncedAt;
    if (syncing) {
      return LocaleKeys.features_home_dashboard_updating.tr();
    }
    if (read == null) {
      return LocaleKeys.features_home_dashboard_notSynced.tr();
    }
    if (!connected) {
      return LocaleKeys.features_home_dashboard_synced.tr(
        namedArgs: {'time': DateFormat.Hm(locale).format(read)},
      );
    }
    final minutes = now.difference(read).inMinutes;
    return minutes < 1
        ? LocaleKeys.features_home_dashboard_justNow.tr()
        : LocaleKeys.features_home_dashboard_minutesAgo.tr(
            namedArgs: {'minutes': '$minutes'},
          );
  }

  String get faceName {
    final active = face;
    if (active == null) {
      return faceFailed
          ? LocaleKeys.features_home_dashboard_face_unread.tr()
          : LocaleKeys.features_home_dashboard_face_reading.tr();
    }
    final saved = active.saved;
    final name = saved == null
        ? switch (active.slot) {
            5 => LocaleKeys.features_home_dashboard_face_photo.tr(),
            7 => LocaleKeys.features_home_dashboard_face_design.tr(),
            _ => LocaleKeys.features_home_dashboard_face_builtIn.tr(
              namedArgs: {'slot': '${active.slot}'},
            ),
          }
        : saved.name.trim().isEmpty
        ? LocaleKeys.features_watchFaces_editor_unnamed.tr()
        : saved.name;
    return LocaleKeys.features_home_dashboard_face_active.tr(
      namedArgs: {'name': name},
    );
  }

  WatchDashboardState copyWith({
    List<HealthDay>? days,
    int? stepGoal,
    int? calorieGoal,
    bool? syncing,
    DateTime? syncedAt,
    int? settingsDiffer,
    ActiveWatchFace? face,
    bool? faceFailed,
  }) => WatchDashboardState(
    face: face ?? this.face,
    faceFailed: faceFailed ?? this.faceFailed,
    days: days ?? this.days,
    stepGoal: stepGoal ?? this.stepGoal,
    calorieGoal: calorieGoal ?? this.calorieGoal,
    syncing: syncing ?? this.syncing,
    syncedAt: syncedAt ?? this.syncedAt,
    notice: notice,
    noticeCount: noticeCount,
    settingsDiffer: settingsDiffer ?? this.settingsDiffer,
  );

  WatchDashboardState notified({required DashboardNotice notice}) =>
      WatchDashboardState(
        face: face,
        faceFailed: faceFailed,
        days: days,
        stepGoal: stepGoal,
        calorieGoal: calorieGoal,
        syncing: syncing,
        syncedAt: syncedAt,
        notice: notice,
        noticeCount: noticeCount + 1,
        settingsDiffer: settingsDiffer,
      );

  @override
  List<Object?> get props => [
    face,
    faceFailed,
    days,
    stepGoal,
    calorieGoal,
    syncing,
    syncedAt,
    notice,
    noticeCount,
    settingsDiffer,
  ];
}
