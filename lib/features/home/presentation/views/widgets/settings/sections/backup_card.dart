import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../drive_backup/presentation/bloc/drive_backup_cubit.dart';
import '../widgets_exports.dart';

class BackupCard extends StatelessWidget {
  const BackupCard({required this.state, super.key});

  final DriveBackupState state;

  Future<void> _confirmRestore(BuildContext context) async {
    final cubit = context.read<DriveBackupCubit>();
    final message = state.restoreMessage(
      locale: Localizations.localeOf(context).toString(),
    );
    final confirmed = await ModalService.showPopup<bool>(
      context: context,
      builder: (dialog) => AppPopupDialog(
        title: LocaleKeys.features_driveBackup_restoreTitle.tr(),
        content: Text(message),
        actions: [
          TextButton(
            key: const Key('drive_backup_restore_cancel'),
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(LocaleKeys.common_words_cancel.tr()),
          ),
          FilledButton(
            key: const Key('drive_backup_restore_confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(LocaleKeys.features_driveBackup_restoreConfirm.tr()),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await cubit.restore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DriveBackupCubit>();
    final locale = Localizations.localeOf(context).toString();
    final status = state.status;
    final operation = state.operation;
    final autoFailure = state.autoFailureText(locale: locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        SettingsFootNote(state.description),
        if (status.restartRequired)
          SettingsBanner(LocaleKeys.features_driveBackup_restartBody.tr()),
        if (autoFailure != null && operation == null)
          SettingsBanner(autoFailure),
        if (status.connected) ...[
          SettingsCard(
            children: [
              SettingsActionRow(
                identifier: 'drive_backup_account',
                title: state.account,
                detail: state.lastBackupText(locale: locale),
              ),
              SettingsSwitchRow(
                identifier: 'drive_backup_auto',
                title: LocaleKeys.features_driveBackup_autoBackup.tr(),
                detail: LocaleKeys.features_driveBackup_autoBackupHint.tr(),
                value: status.autoBackup,
                onChanged: state.canAct
                    ? (value) => unawaited(cubit.setAutoBackup(enabled: value))
                    : null,
              ),
            ],
          ),
          SettingsPillButton(
            identifier: 'drive_backup_upload',
            label: LocaleKeys.features_driveBackup_backup.tr(),
            wide: true,
            onPressed: state.canAct ? () => unawaited(cubit.backup()) : null,
          ),
          SettingsPillButton(
            identifier: 'drive_backup_restore',
            label: LocaleKeys.features_driveBackup_restore.tr(),
            wide: true,
            onPressed: state.canAct
                ? () => unawaited(_confirmRestore(context))
                : null,
          ),
          SettingsPillButton(
            identifier: 'drive_backup_disconnect',
            label: LocaleKeys.features_driveBackup_disconnect.tr(),
            wide: true,
            danger: true,
            onPressed: state.busy ? null : () => unawaited(cubit.disconnect()),
          ),
        ] else if (status.available)
          SettingsPillButton(
            identifier: 'drive_backup_connect',
            label: LocaleKeys.features_driveBackup_connect.tr(),
            wide: true,
            onPressed: state.canAct ? () => unawaited(cubit.connect()) : null,
          ),
        if (operation != null) ...[
          LinearProgressIndicator(semanticsLabel: operation.label),
          SettingsFootNote(operation.label),
        ],
      ],
    );
  }
}
