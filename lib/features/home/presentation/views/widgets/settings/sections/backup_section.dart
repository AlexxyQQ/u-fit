import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../drive_backup/presentation/bloc/drive_backup_cubit.dart';
import '../widgets_exports.dart';
import 'backup_card.dart';

class BackupSettingsSection extends StatelessWidget {
  const BackupSettingsSection({super.key});

  Future<void> _showRestart(BuildContext context) =>
      ModalService.showPopup<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => PopScope(
          canPop: false,
          child: AppPopupDialog(
            title: LocaleKeys.features_driveBackup_restartTitle.tr(),
            content: Text(
              LocaleKeys.features_driveBackup_restartBody.tr(),
              key: const Key('drive_backup_restart_dialog'),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => BlocProvider<DriveBackupCubit>(
    create: (_) => context.read<GetIt>()<DriveBackupCubit>(),
    child: MultiBlocListener(
      listeners: [
        BlocListener<DriveBackupCubit, DriveBackupState>(
          listenWhen: (previous, current) =>
              !previous.status.restartRequired &&
              current.status.restartRequired,
          listener: (context, _) => unawaited(_showRestart(context)),
        ),
        BlocListener<DriveBackupCubit, DriveBackupState>(
          listenWhen: (previous, current) =>
              !previous.saved && current.saved ||
              !previous.savedLocal && current.savedLocal ||
              previous.failure != current.failure && current.failure != null,
          listener: (context, state) => ModalService.showToast(
            context: context,
            message:
                state.failure?.displayText ??
                state.savedMessage ??
                LocaleKeys.features_driveBackup_saved.tr(),
            tone: state.failure == null ? StatusTone.success : StatusTone.error,
          ),
        ),
      ],
      child: BlocBuilder<DriveBackupCubit, DriveBackupState>(
        builder: (context, state) => SettingsGroup(
          identifier: 'settings_group_backup',
          title: LocaleKeys.features_driveBackup_title.tr(),
          summary: state.summary,
          children: [BackupCard(state: state)],
        ),
      ),
    ),
  );
}
