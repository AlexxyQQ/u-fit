import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../bloc/watch_controls_bloc.dart';
import '../widgets/watch_controls/widgets_exports.dart';

@RoutePage()
class WatchControlsScreen extends StatelessWidget implements AutoRouteWrapper {
  const WatchControlsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider<WatchControlsBloc>(
    create: (_) =>
        context.read<GetIt>()<WatchControlsBloc>()
          ..add(const WatchControlsStarted()),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.features_watchControls_title.tr()),
        actions: [
          IconButton(
            key: const Key('watch_controls_refresh'),
            tooltip: LocaleKeys.features_watchControls_refresh.tr(),
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<WatchControlsBloc>().add(
              const WatchControlsRefreshed(),
            ),
          ),
        ],
      ),
      body: AppContent(
        child: BlocBuilder<WatchControlsBloc, WatchControlsState>(
          builder: (context, state) {
            final bloc = context.read<WatchControlsBloc>();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (!state.ready)
                  Text(LocaleKeys.features_watchControls_notReady.tr()),
                if (state.busy) const LinearProgressIndicator(),
                if (state.hasUnsent)
                  UnsentSettingsBanner(
                    onRetry: () => bloc.add(const WatchControlsRetried()),
                  ),
                if (state.failed)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      LocaleKeys.features_watchControls_failed.tr(),
                      key: const Key('watch_controls_failed'),
                    ),
                  ),
                OutlinedButton.icon(
                  key: const Key('watch_controls_find'),
                  icon: const Icon(Icons.vibration),
                  label: Text(LocaleKeys.features_watchControls_find.tr()),
                  onPressed: state.canAct
                      ? () => bloc.add(const WatchControlsFindRequested())
                      : null,
                ),
                if (state.alarms case final alarms?)
                  AlarmsCard(alarms: alarms, enabled: state.canAct),
                for (final entry in state.options.entries)
                  WatchOptionCard(
                    option: entry.key,
                    values: entry.value,
                    onChanged: state.canAct
                        ? (values) => bloc.add(
                            WatchControlsOptionChanged(
                              option: entry.key,
                              values: values,
                            ),
                          )
                        : null,
                  ),
                ContactsCard(contacts: state.contacts, enabled: state.canAct),
              ],
            );
          },
        ),
      ),
    );
  }
}
