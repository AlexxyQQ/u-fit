import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../widgets_exports.dart';
import 'background_run_row.dart';

class ConnectionSettingsSection extends StatelessWidget {
  const ConnectionSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WatchConnectionBloc>();
    final state = context.watch<WatchConnectionBloc>().state;
    final remembered = state.remembered;
    final paired = remembered != null;
    return SettingsGroup(
      identifier: 'settings_group_connection',
      title: LocaleKeys.features_home_settings_connection_title.tr(),
      summary: LocaleKeys.features_home_settings_connection_summary.tr(),
      children: [
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: SettingsPillButton(
                identifier: 'settings_connection_toggle',
                label: state.isLinkActive
                    ? LocaleKeys.features_watchConnection_disconnect.tr()
                    : LocaleKeys.features_watchConnection_reconnect.tr(),
                onPressed: !paired
                    ? null
                    : state.isLinkActive
                    ? () => bloc.add(const WatchDisconnectRequested())
                    : () => bloc.add(
                        WatchConnectRequested(
                          id: remembered.id,
                          name: remembered.name,
                        ),
                      ),
              ),
            ),
            Expanded(
              child: SettingsPillButton(
                identifier: 'settings_connection_forget',
                label: LocaleKeys
                    .features_home_settings_connectionSection_forgetButton
                    .tr(),
                danger: true,
                onPressed: paired ? () => _confirmForget(context, bloc) : null,
              ),
            ),
          ],
        ),
        const BackgroundRunRow(),
      ],
    );
  }

  Future<void> _confirmForget(
    BuildContext context,
    WatchConnectionBloc bloc,
  ) async {
    final confirmed = await ModalService.showPopup<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(
          LocaleKeys.features_home_settings_connectionSection_forgetTitle.tr(),
        ),
        content: Text(
          LocaleKeys.features_home_settings_connectionSection_forgetBody.tr(),
        ),
        actions: [
          TextButton(
            key: const Key('settings_connection_forget_cancel'),
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(LocaleKeys.common_words_cancel.tr()),
          ),
          FilledButton(
            key: const Key('settings_connection_forget_confirm'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(
              LocaleKeys.features_home_settings_connectionSection_forgetConfirm
                  .tr(),
            ),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      bloc.add(const WatchForgetRequested());
    }
  }
}
