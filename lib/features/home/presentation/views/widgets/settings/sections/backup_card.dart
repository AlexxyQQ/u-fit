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
          Semantics(
            identifier: 'drive_backup_restore_cancel',
            button: true,
            child: TextButton(
              key: const Key('drive_backup_restore_cancel'),
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text(LocaleKeys.common_words_cancel.tr()),
            ),
          ),
          Semantics(
            identifier: 'drive_backup_restore_confirm',
            button: true,
            child: FilledButton(
              key: const Key('drive_backup_restore_confirm'),
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(LocaleKeys.features_driveBackup_restoreConfirm.tr()),
            ),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await cubit.restore();
    }
  }

  Future<void> _confirmLocalRestore(BuildContext context) async {
    final cubit = context.read<DriveBackupCubit>();
    final confirmed = await ModalService.showPopup<bool>(
      context: context,
      builder: (dialog) => AppPopupDialog(
        title: LocaleKeys.features_driveBackup_localRestoreTitle.tr(),
        content: Text(LocaleKeys.features_driveBackup_localRestoreMessage.tr()),
        actions: [
          Semantics(
            identifier: 'local_backup_restore_cancel',
            button: true,
            child: TextButton(
              key: const Key('local_backup_restore_cancel'),
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text(LocaleKeys.common_words_cancel.tr()),
            ),
          ),
          Semantics(
            identifier: 'local_backup_restore_confirm',
            button: true,
            child: FilledButton(
              key: const Key('local_backup_restore_confirm'),
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(LocaleKeys.features_driveBackup_restoreConfirm.tr()),
            ),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await cubit.restoreLocal();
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
        if (status.restartRequired)
          SettingsBanner(LocaleKeys.features_driveBackup_restartBody.tr()),
        SettingsCard(
          children: [
            SettingsActionRow(
              identifier: 'local_backup_status',
              title: LocaleKeys.features_driveBackup_localTitle.tr(),
              detail: state.lastLocalBackupText(locale: locale),
            ),
          ],
        ),
        SettingsFootNote(LocaleKeys.features_driveBackup_localDescription.tr()),
        SettingsPillButton(
          identifier: 'local_backup_save',
          label: LocaleKeys.features_driveBackup_localSave.tr(),
          wide: true,
          onPressed: state.canAct ? () => unawaited(cubit.saveLocal()) : null,
        ),
        SettingsPillButton(
          identifier: 'local_backup_restore',
          label: LocaleKeys.features_driveBackup_localRestore.tr(),
          wide: true,
          onPressed: state.canAct
              ? () => unawaited(_confirmLocalRestore(context))
              : null,
        ),
        SettingsFootNote(state.description),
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
