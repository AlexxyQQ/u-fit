import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../bloc/watch_connection_bloc.dart';
import '../widgets/watch_connection/widgets_exports.dart';

@RoutePage()
class WatchConnectionScreen extends StatefulWidget {
  const WatchConnectionScreen({super.key});

  @override
  State<WatchConnectionScreen> createState() => _WatchConnectionScreenState();
}

class _WatchConnectionScreenState extends State<WatchConnectionScreen> {
  late final WatchConnectionBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<WatchConnectionBloc>();
  }

  @override
  void dispose() {
    _bloc.add(const WatchScanStopped());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          LocaleKeys.features_watchConnection_title.tr(),
          key: const Key('watch_title'),
        ),
      ),
      body: AppContent(
        child: BlocConsumer<WatchConnectionBloc, WatchConnectionState>(
          listenWhen: (previous, current) =>
              current.failure != null && previous.failure != current.failure,
          listener: (context, state) => ModalService.showToast(
            context: context,
            message: state.errorMessage!,
            tone: StatusTone.error,
          ),
          builder: (context, state) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              WatchStatusCard(state: state),
              const SizedBox(height: 16),
              Semantics(
                identifier: 'watch_scan_button',
                child: FilledButton.icon(
                  key: const Key('watch_scan_button'),
                  icon: Icon(state.isScanning ? Icons.stop : Icons.search),
                  onPressed: () => _bloc.add(
                    state.isScanning
                        ? const WatchScanStopped()
                        : const WatchScanStarted(),
                  ),
                  label: Text(
                    state.isScanning
                        ? LocaleKeys.features_watchConnection_stopScan.tr()
                        : LocaleKeys.features_watchConnection_scan.tr(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (state.isScanning)
                LinearProgressIndicator(
                  semanticsLabel: LocaleKeys.features_watchConnection_scanning
                      .tr(),
                ),
              if (state.watches.isEmpty && !state.isScanning)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    LocaleKeys.features_watchConnection_empty.tr(),
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final watch in state.watches)
                DiscoveredWatchTile(
                  watch: watch,
                  onTap: state.canConnect
                      ? () => _bloc.add(
                          WatchConnectRequested(id: watch.id, name: watch.name),
                        )
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
