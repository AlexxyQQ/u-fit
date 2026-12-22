part of 'drive_backup_cubit.dart';

final class DriveBackupState extends Equatable {
  const DriveBackupState({
    required this.status,
    this.operation,
    this.failure,
    this.saved = false,
  });

  final DriveBackupStatus status;
  final DriveBackupOperation? operation;
  final Failure? failure;
  final bool saved;

  bool get busy => operation != null;

  bool get canAct => !busy && !status.restartRequired;

  String get summary =>
      status.email ?? LocaleKeys.features_driveBackup_summary.tr();

  String get description => status.available
      ? LocaleKeys.features_driveBackup_description.tr()
      : LocaleKeys.features_driveBackup_unavailable.tr();

  String get account =>
      LocaleKeys.features_driveBackup_account.tr(args: [status.email ?? '']);

  String lastBackupText({required String locale}) {
    final at = status.lastBackupAt;
    return at == null
        ? LocaleKeys.features_driveBackup_neverBackedUp.tr()
        : LocaleKeys.features_driveBackup_lastBackup.tr(
            args: [dateText(at: at, locale: locale)],
          );
  }

  String? autoFailureText({required String locale}) {
    final at = status.autoBackupFailedAt;
    final reason = status.autoBackupFailureKey;
    return at == null || reason == null
        ? null
        : LocaleKeys.features_driveBackup_autoFailed.tr(
            args: [
              dateText(at: at, locale: locale),
              reason.tr(),
            ],
          );
  }

  String restoreMessage({required String locale}) {
    final at = status.lastBackupAt;
    return at == null
        ? LocaleKeys.features_driveBackup_restoreMessage.tr()
        : LocaleKeys.features_driveBackup_restoreMessageDated.tr(
            args: [dateText(at: at, locale: locale)],
          );
  }

  String dateText({required DateTime at, required String locale}) =>
      DateFormat.yMMMd(locale).add_jm().format(at);

  DriveBackupState withStatus({required DriveBackupStatus status}) =>
      DriveBackupState(
        status: status,
        operation: operation,
        failure: failure,
        saved: saved,
      );

  @override
  List<Object?> get props => [status, operation, failure, saved];
}
