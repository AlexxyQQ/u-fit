part of 'connected_apps_cubit.dart';

final class ConnectedAppsState extends Equatable {
  const ConnectedAppsState({
    required this.overview,
    this.operation,
    this.activeKind,
    this.failure,
    this.notice,
  });

  final ConnectedAppsOverview overview;
  final ConnectedAppsOperation? operation;
  final ConnectedAppKind? activeKind;
  final Failure? failure;
  final ConnectedAppsNotice? notice;

  bool get busy => operation != null;

  String get summary {
    final count = overview.connectedCount;
    return count == 0
        ? LocaleKeys.features_home_settings_appsSection_none.tr()
        : LocaleKeys.features_connectedApps_connectedCount.tr(
            namedArgs: {'count': '$count'},
          );
  }

  String detailFor({
    required ConnectedAppStatus status,
    required String locale,
  }) {
    if (!status.isAvailable) {
      return LocaleKeys.features_connectedApps_unavailable.tr();
    }
    if (!status.isConnected) {
      return status.kind.note;
    }
    final syncedAt = status.lastSyncedAt;
    final account = status.accountLabel;
    final syncLine = syncedAt == null
        ? LocaleKeys.features_connectedApps_neverSynced.tr()
        : LocaleKeys.features_connectedApps_lastSynced.tr(
            namedArgs: {'time': _formatDate(at: syncedAt, locale: locale)},
          );
    if (account != null && account.isNotEmpty) {
      final accountLine = LocaleKeys.features_connectedApps_connectedAs.tr(
        namedArgs: {'account': account},
      );
      return '$accountLine · $syncLine';
    }
    return syncLine;
  }

  String _formatDate({required DateTime at, required String locale}) =>
      DateFormat.yMMMd(locale).add_jm().format(at);

  @override
  List<Object?> get props => [overview, operation, activeKind, failure, notice];
}
