import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../bloc/watch_connection_bloc.dart';

class WatchStatusCard extends StatelessWidget {
  const WatchStatusCard({required this.state, super.key});

  final WatchConnectionState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WatchConnectionBloc>();
    final name = state.linkedName;
    final remembered = state.remembered;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              identifier: 'watch_status',
              liveRegion: true,
              child: ListTile(
                key: const Key('watch_status'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(state.statusIcon),
                title: Text(state.statusTitle),
                subtitle: name == null
                    ? null
                    : Text([name, ?state.watchDetails].join('\n')),
              ),
            ),
            if (state.isBusy)
              LinearProgressIndicator(semanticsLabel: state.statusTitle),
            if (state.sessionError case final error?)
              Padding(
                key: const Key('watch_session_error'),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                if (state.isLinkActive)
                  Semantics(
                    identifier: 'watch_disconnect_button',
                    child: FilledButton.tonal(
                      key: const Key('watch_disconnect_button'),
                      onPressed: () =>
                          bloc.add(const WatchDisconnectRequested()),
                      child: Text(
                        LocaleKeys.features_watchConnection_disconnect.tr(),
                      ),
                    ),
                  ),
                if (state.canReconnect && remembered != null)
                  Semantics(
                    identifier: 'watch_reconnect_button',
                    child: FilledButton(
                      key: const Key('watch_reconnect_button'),
                      onPressed: () => bloc.add(
                        WatchConnectRequested(
                          id: remembered.id,
                          name: remembered.name,
                        ),
                      ),
                      child: Text(
                        LocaleKeys.features_watchConnection_reconnect.tr(),
                      ),
                    ),
                  ),
                if (remembered != null)
                  Semantics(
                    identifier: 'watch_forget_button',
                    child: TextButton(
                      key: const Key('watch_forget_button'),
                      onPressed: () => bloc.add(const WatchForgetRequested()),
                      child: Text(
                        LocaleKeys.features_watchConnection_forget.tr(),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
