import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../../../home/presentation/views/widgets/dashboard/widgets_exports.dart';
import '../../../../permission/domain/enums/app_permission.dart';
import '../../../../permission/presentation/bloc/permission_bloc.dart';
import '../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../bloc/phone_events_bloc.dart';
import '../../enums/permission_checklist_item.dart';
import '../widgets/phone_events/widgets_exports.dart';

@RoutePage()
class PhoneEventsScreen extends StatefulWidget implements AutoRouteWrapper {
  const PhoneEventsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider<PermissionBloc>(
      create: (_) => context.read<GetIt>()<PermissionBloc>(),
      child: this,
    );
  }

  @override
  State<PhoneEventsScreen> createState() => _PhoneEventsScreenState();
}

class _PhoneEventsScreenState extends State<PhoneEventsScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshPermissions);
    _refreshPermissions();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _refreshPermissions() {
    context.read<PhoneEventsBloc>().add(const PhoneEventsAccessChecked());
    final permissions = context.read<PermissionBloc>();
    for (final item in PermissionChecklistItem.available) {
      final permission = item.permission;
      if (permission != null) {
        permissions.add(PermissionChecked(permission));
      }
    }
  }

  void _clear() {
    FeedbackScope.cue(context, cue: FeedbackCue.detent);
    context.read<PhoneEventsBloc>().add(const PhoneEventsHistoryCleared());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Localizations.localeOf(context);
    final connection = context.watch<WatchConnectionBloc>().state;
    return Scaffold(
      appBar: AppBar(),
      body: AppContent(
        child: BlocConsumer<PhoneEventsBloc, PhoneEventsState>(
          listenWhen: (previous, current) =>
              current.failure != null && previous.failure != current.failure,
          listener: (context, state) => ModalService.showToast(
            context: context,
            message: state.errorMessage!,
            tone: StatusTone.error,
          ),
          builder: (context, state) => ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            children: [
              Semantics(
                identifier: 'phone_events_title',
                header: true,
                child: Text(
                  LocaleKeys.features_phoneEvents_title.tr(),
                  key: const Key('phone_events_title'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    letterSpacing: -0.7,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (!connection.isReady) ...[
                WatchBanner(
                  state: connection,
                  offline: LocaleKeys.features_phoneEvents_offline.tr(),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              NotifyHero(
                messages: state.forwardsMessages,
                calls:
                    state.settings.forwardCalls &&
                    context.watch<PermissionBloc>().state.isGranted(
                      AppPermission.phone,
                    ),
                senderOnly: state.settings.hideMessageText,
              ),
              const SizedBox(height: AppSpacing.lg),
              ForwardingRows(state: state),
              const SizedBox(height: AppSpacing.lg),
              GroupTitle(title: LocaleKeys.features_phoneEvents_apps.tr()),
              AppRows(state: state),
              const SizedBox(height: AppSpacing.lg),
              GroupTitle(
                title: LocaleKeys.features_phoneEvents_permissionsTitle.tr(),
              ),
              PermissionChecklist(
                hasNotificationAccess: state.hasNotificationAccess,
              ),
              const SizedBox(height: AppSpacing.lg),
              GroupTitle(
                title: LocaleKeys.features_phoneEvents_recentTitle.tr(),
                action: Semantics(
                  identifier: 'phone_events_clear_button',
                  child: TextButton(
                    key: const Key('phone_events_clear_button'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      textStyle: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: state.entries.isEmpty ? null : _clear,
                    child: Text(LocaleKeys.features_phoneEvents_clear.tr()),
                  ),
                ),
              ),
              ListCard(
                children: [
                  if (state.entries.isEmpty) const RecentEmpty(),
                  for (final entry in state.entries)
                    PhoneEventTile(entry: entry),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
