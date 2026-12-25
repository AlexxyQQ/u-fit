import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../settings_action_row.dart';

class BackgroundRunRow extends StatefulWidget {
  const BackgroundRunRow({super.key});

  @override
  State<BackgroundRunRow> createState() => _BackgroundRunRowState();
}

class _BackgroundRunRowState extends State<BackgroundRunRow>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<WatchConnectionBloc>().add(const WatchBackgroundChecked());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<WatchConnectionBloc>().add(const WatchBackgroundChecked());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unrestricted = context.select<WatchConnectionBloc, bool>(
      (bloc) => bloc.state.backgroundUnrestricted,
    );
    if (unrestricted) {
      return const SizedBox.shrink();
    }
    return SettingsActionRow(
      identifier: 'settings_background_run',
      title: LocaleKeys.features_home_settings_connectionSection_backgroundTitle
          .tr(),
      detail: LocaleKeys
          .features_home_settings_connectionSection_backgroundDetail
          .tr(),
      onTap: () => context.read<WatchConnectionBloc>().add(
        const WatchBackgroundRequested(),
      ),
    );
  }
}
