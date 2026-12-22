import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../../../watch_faces/presentation/bloc/face_live_cubit.dart';
import '../../bloc/watch_dashboard_cubit.dart';
import '../../enums/dashboard_tab.dart';
import '../widgets/dashboard/widgets_exports.dart';
import '../widgets/home/widgets_exports.dart';

@RoutePage()
class WatchTabScreen extends StatefulWidget implements AutoRouteWrapper {
  const WatchTabScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<FaceLiveCubit>(
        create: (_) => context.read<GetIt>()<FaceLiveCubit>(),
      ),
      BlocProvider<WatchDashboardCubit>(
        create: (_) {
          final cubit = context.read<GetIt>()<WatchDashboardCubit>();
          if (context.read<WatchConnectionBloc>().state.isReady) {
            unawaited(cubit.sync(quiet: true));
            cubit.watchFace();
          }
          return cubit;
        },
      ),
    ],
    child: this,
  );

  @override
  State<WatchTabScreen> createState() => _WatchTabScreenState();
}

class _WatchTabScreenState extends State<WatchTabScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      setState(() {});
      if (timer.tick % WatchDashboardCubit.autoSync.inMinutes == 0 &&
          context.read<WatchConnectionBloc>().state.isReady) {
        unawaited(context.read<WatchDashboardCubit>().sync(quiet: true));
      }
    });
  }

  Future<void> _syncAndCheck(BuildContext context) async {
    final cubit = context.read<WatchDashboardCubit>();
    await cubit.sync(quiet: true);
    await cubit.checkSettings();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    const tab = DashboardTab.watch;
    final connection = context.watch<WatchConnectionBloc>().state;
    final dashboard = context.watch<WatchDashboardCubit>().state;
    final ready = connection.isReady;
    return MultiBlocListener(
      listeners: [
        BlocListener<WatchConnectionBloc, WatchConnectionState>(
          listenWhen: (previous, current) =>
              !previous.isReady && current.isReady,
          listener: (context, _) {
            context.read<WatchDashboardCubit>().watchFace();
            unawaited(_syncAndCheck(context));
          },
        ),
        BlocListener<WatchDashboardCubit, WatchDashboardState>(
          listenWhen: (previous, current) =>
              previous.noticeCount != current.noticeCount,
          listener: (context, state) => ModalService.showToast(
            context: context,
            message: state.notice!.message,
            tone: state.notice!.tone,
          ),
        ),
      ],
      child: AppContent(
        child: RefreshIndicator(
          onRefresh: () => ready
              ? context.read<WatchDashboardCubit>().sync()
              : Future<void>.value(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              // #dash-scroll-body 108 + .dash-subview 20.
              TabDock.clearance + AppSpacing.xl,
            ),
            children: [
              PageHead(
                identifier: tab.titleIdentifier,
                kicker: tab.kicker,
                title:
                    connection.linkedName ??
                    LocaleKeys.features_home_dashboard_noWatch.tr(),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (!ready) ...[
                WatchBanner(state: connection),
                const SizedBox(height: AppSpacing.lg),
              ],
              DashboardHero(
                ready: ready,
                face: dashboard.face,
                faceName: dashboard.faceName,
              ),
              const SizedBox(height: AppSpacing.lg),
              GlanceBar(connection: connection, syncing: dashboard.syncing),
              const SizedBox(height: AppSpacing.lg),
              if (ready && dashboard.settingsDiffer > 0) ...[
                RestoreSettingsCard(count: dashboard.settingsDiffer),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (ready || connection.remembered != null) ...[
                HealthToday(
                  state: dashboard,
                  now: DateTime.now(),
                  connected: ready,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              DashboardRows(ready: ready),
            ],
          ),
        ),
      ),
    );
  }
}
