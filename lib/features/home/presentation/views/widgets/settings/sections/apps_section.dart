import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../connected_apps/domain/entities/connected_app_status.dart';
import '../../../../../../connected_apps/domain/enums/connected_app_kind.dart';
import '../../../../../../connected_apps/presentation/bloc/connected_apps_cubit.dart';
import '../../../../../../connected_apps/presentation/enums/connected_app_kind_content.dart';
import '../../../../../../connected_apps/presentation/views/widgets/widgets_exports.dart';
import '../widgets_exports.dart';

class AppsSettingsSection extends StatelessWidget {
  const AppsSettingsSection({super.key});

  Future<void> _connectStrava(BuildContext context) async {
    final cubit = context.read<ConnectedAppsCubit>();
    var request = await cubit.prepareStravaAuth();
    if (!context.mounted) {
      return;
    }
    String? enteredClientId;
    String? enteredClientSecret;
    if (request == null) {
      final setup = await ModalService.showPopup<StravaSetupResult>(
        context: context,
        builder: (_) => const StravaSetupDialog(),
      );
      if (setup == null || !context.mounted) {
        return;
      }
      enteredClientId = setup.clientId;
      enteredClientSecret = setup.clientSecret;
      request = await cubit.prepareStravaAuth(
        clientId: enteredClientId,
        clientSecret: enteredClientSecret,
      );
      if (request == null || !context.mounted) {
        return;
      }
    }
    final code = await ModalService.showSheet<String>(
      context: context,
      builder: (_) => StravaAuthSheet(request: request!),
    );
    if (code == null || code.trim().isEmpty || !context.mounted) {
      return;
    }
    await cubit.connect(
      kind: ConnectedAppKind.strava,
      authorizationCode: code,
      clientId: enteredClientId,
      clientSecret: enteredClientSecret,
    );
  }

  Future<void> _connectApp(
    BuildContext context, {
    required ConnectedAppKind kind,
  }) async {
    if (kind == ConnectedAppKind.strava) {
      await _connectStrava(context);
      return;
    }
    await context.read<ConnectedAppsCubit>().connect(kind: kind);
  }

  Widget _buildAppRow(
    BuildContext context, {
    required ConnectedAppsState state,
    required ConnectedAppStatus status,
    required String locale,
  }) {
    final cubit = context.read<ConnectedAppsCubit>();
    final segment = status.kind.keySegment;
    final detail = state.detailFor(status: status, locale: locale);
    final busy = state.busy;

    if (status.isConnected) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            SettingsRowText(title: status.kind.title, detail: detail),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                SettingsPillButton(
                  identifier: 'settings_apps_${segment}_sync',
                  label: LocaleKeys.features_connectedApps_sync.tr(),
                  onPressed: busy
                      ? null
                      : () => unawaited(cubit.sync(kind: status.kind)),
                ),
                SettingsPillButton(
                  identifier: 'settings_apps_${segment}_disconnect',
                  label: LocaleKeys.features_connectedApps_disconnect.tr(),
                  danger: true,
                  onPressed: busy
                      ? null
                      : () => unawaited(cubit.disconnect(kind: status.kind)),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final actionLabel = status.needsSetup
        ? LocaleKeys.features_connectedApps_setUp.tr()
        : LocaleKeys.features_home_settings_appsSection_connect.tr();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: SettingsRowText(title: status.kind.title, detail: detail),
          ),
          SettingsPillButton(
            identifier: 'settings_apps_$segment',
            label: actionLabel,
            onPressed: !status.isAvailable || busy
                ? null
                : () => unawaited(_connectApp(context, kind: status.kind)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return BlocProvider<ConnectedAppsCubit>(
      create: (_) => context.read<GetIt>()<ConnectedAppsCubit>(),
      child: BlocListener<ConnectedAppsCubit, ConnectedAppsState>(
        listenWhen: (previous, current) =>
            previous.failure != current.failure && current.failure != null ||
            previous.notice != current.notice && current.notice != null,
        listener: (context, state) {
          final failure = state.failure;
          final notice = state.notice;
          if (failure != null) {
            ModalService.showToast(
              context: context,
              message: failure.displayText,
              tone: StatusTone.error,
            );
          } else if (notice != null) {
            ModalService.showToast(
              context: context,
              message: notice.message,
              tone: StatusTone.success,
            );
          }
        },
        child: BlocBuilder<ConnectedAppsCubit, ConnectedAppsState>(
          builder: (context, state) {
            final cubit = context.read<ConnectedAppsCubit>();
            final operation = state.operation;
            return SettingsGroup(
              identifier: 'settings_group_apps',
              title: LocaleKeys.features_home_settings_apps_title.tr(),
              summary: state.summary,
              children: [
                if (state.failure != null)
                  SettingsBanner(state.failure!.displayText),
                SettingsCard(
                  children: [
                    for (final status in state.overview.all)
                      _buildAppRow(
                        context,
                        state: state,
                        status: status,
                        locale: locale,
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        spacing: 12,
                        children: [
                          Expanded(
                            child: SettingsRowText(
                              title: LocaleKeys
                                  .features_home_settings_apps_export
                                  .tr(),
                              detail: LocaleKeys
                                  .features_home_settings_apps_exportDetail
                                  .tr(),
                            ),
                          ),
                          SettingsPillButton(
                            identifier: 'settings_apps_export',
                            label: LocaleKeys
                                .features_home_settings_appsSection_exportButton
                                .tr(),
                            onPressed: state.busy
                                ? null
                                : () => unawaited(cubit.exportCsv()),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (operation != null) ...[
                  LinearProgressIndicator(semanticsLabel: operation.label),
                  SettingsFootNote(operation.label),
                ],
                SettingsFootNote(
                  LocaleKeys.features_home_settings_apps_linkDetail.tr(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
