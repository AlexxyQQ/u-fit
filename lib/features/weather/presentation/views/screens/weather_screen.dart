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
import '../../../domain/enums/weather_source.dart';
import '../../bloc/weather_bloc.dart';
import '../widgets/widgets_exports.dart';

@RoutePage()
class WeatherScreen extends StatefulWidget implements AutoRouteWrapper {
  const WeatherScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider<PermissionBloc>(
    create: (_) =>
        context.read<GetIt>()<PermissionBloc>()
          ..add(const PermissionChecked(AppPermission.location)),
    child: this,
  );

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late final TextEditingController _city;
  late final AppLifecycleListener _lifecycle;
  bool _awaiting = false;

  @override
  void initState() {
    super.initState();
    _city = TextEditingController(text: context.read<WeatherBloc>().state.city);
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<PermissionBloc>().add(
        const PermissionChecked(AppPermission.location),
      ),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _city.dispose();
    super.dispose();
  }

  void _allow() {
    final permissions = context.read<PermissionBloc>();
    permissions.add(
      permissions.state.requestEventFor(permission: AppPermission.location),
    );
  }

  void _send({required WeatherSource source}) {
    if (source == WeatherSource.here) {
      _awaiting = true;
      context.read<WeatherBloc>().add(const WeatherSyncRequested());
      return;
    }
    if (_city.text.trim().isEmpty) {
      ModalService.showToast(
        context: context,
        message: LocaleKeys.features_weather_typeCity.tr(),
        tone: StatusTone.error,
      );
      return;
    }
    _awaiting = true;
    context.read<WeatherBloc>().add(WeatherSyncRequested(city: _city.text));
  }

  void _report(WeatherState state) {
    if (!_awaiting) {
      return;
    }
    _awaiting = false;
    if (state.failure case final failure?) {
      ModalService.showToast(
        context: context,
        message: failure.displayText,
        tone: StatusTone.error,
      );
    } else if (state.sent ?? false) {
      FeedbackScope.cue(context, cue: FeedbackCue.chime);
      ModalService.showToast(
        context: context,
        message: LocaleKeys.features_weather_sent.tr(),
        tone: StatusTone.success,
      );
    } else {
      ModalService.showToast(
        context: context,
        message: LocaleKeys.features_weather_notSent.tr(),
        tone: StatusTone.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final connection = context.watch<WatchConnectionBloc>().state;
    final ready = connection.isReady;
    final located = context.select<PermissionBloc, bool>(
      (bloc) => bloc.state.isGranted(AppPermission.location),
    );
    final hairline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );
    return Scaffold(
      body: AppContent(
        child: BlocConsumer<WeatherBloc, WeatherState>(
          listenWhen: (previous, current) => previous.busy && !current.busy,
          listener: (context, state) => _report(state),
          builder: (context, state) {
            final here = state.source == WeatherSource.here;
            final locationOff = here && !located;
            return ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                MediaQuery.paddingOf(context).top + AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.lg,
                  children: [
                    BackLink(
                      identifier: 'weather_back',
                      label: LocaleKeys.features_weather_back.tr(),
                    ),
                    Semantics(
                      identifier: 'weather_title',
                      header: true,
                      child: Text(
                        LocaleKeys.features_weather_title.tr(),
                        key: const Key('weather_title'),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          letterSpacing: -0.7,
                          height: 1.15,
                        ),
                      ),
                    ),
                    if (!ready)
                      WatchBanner(
                        state: connection,
                        offline: LocaleKeys.features_weather_offline.tr(),
                      ),
                    Semantics(
                      label: LocaleKeys.features_weather_from_label.tr(),
                      child: SegmentedChoice<WeatherSource>(
                        identifier: 'weather_from',
                        options: WeatherSource.values,
                        selected: state.source,
                        labelOf: (source) => switch (source) {
                          WeatherSource.here =>
                            LocaleKeys.features_weather_from_here,
                          WeatherSource.city =>
                            LocaleKeys.features_weather_from_city,
                        }.tr(),
                        onSelected: (source) => context.read<WeatherBloc>().add(
                          WeatherScheduleChanged(source: source),
                        ),
                      ),
                    ),
                    if (!here)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 6,
                          children: [
                            Text(
                              LocaleKeys.features_weather_city.tr(),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Semantics(
                              identifier: 'weather_city',
                              label: LocaleKeys.features_weather_city.tr(),
                              child: TextField(
                                key: const Key('weather_city'),
                                controller: _city,
                                maxLength: 40,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) =>
                                    _send(source: WeatherSource.city),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 14,
                                ),
                                decoration: InputDecoration(
                                  counterText: '',
                                  isDense: true,
                                  filled: true,
                                  fillColor: scheme.surfaceContainerHighest,
                                  constraints: const BoxConstraints(
                                    minHeight: 46,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 13,
                                  ),
                                  border: hairline,
                                  enabledBorder: hairline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    WeatherCard(
                      state: state,
                      ready: ready,
                      locationOff: locationOff,
                    ),
                    WeatherScheduleCard(state: state, ready: ready),
                    if (state.isPausedForSafety)
                      Semantics(
                        liveRegion: true,
                        child: IconNote(
                          key: const Key('weather_held'),
                          icon: Icons.pause_circle_outline,
                          text: LocaleKeys.features_weather_held.tr(),
                          semanticLabel: LocaleKeys.features_weather_held.tr(),
                        ),
                      ),
                    RaisedButton(
                      identifier: 'weather_send',
                      label:
                          (locationOff
                                  ? LocaleKeys.features_weather_allow
                                  : ready
                                  ? LocaleKeys.features_weather_send
                                  : LocaleKeys.features_weather_notConnected)
                              .tr(),
                      onPressed: locationOff
                          ? _allow
                          : ready && !state.busy
                          ? () => _send(source: state.source)
                          : null,
                    ),
                    IconNote(
                      key: const Key('weather_privacy'),
                      icon: Icons.place_outlined,
                      text: state.shortPrivacyText,
                      semanticLabel: state.privacyText,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
