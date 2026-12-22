import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../app/router/app_router.gr.dart';
import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../bloc/watch_settings_bloc.dart';
import '../widgets/watch_controls/widgets_exports.dart';

@RoutePage()
class WatchSettingsScreen extends StatelessWidget implements AutoRouteWrapper {
  const WatchSettingsScreen({super.key});

  static const _languageNames = [
    'English',
    '中文',
    '日本語',
    '한국어',
    'Deutsch',
    'Français',
    'Español',
    'العربية',
    'Русский',
    '繁體中文',
    'Українська',
    'Italiano',
    'Português',
    'Nederlands',
    'Polski',
    'Svenska',
    'Suomi',
    'Dansk',
    'Norsk',
    'Magyar',
    'Čeština',
    'Български',
    'Română',
    'Slovenčina',
    'Latviešu',
  ];
  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider<WatchSettingsBloc>(
    create: (_) =>
        context.read<GetIt>()<WatchSettingsBloc>()
          ..add(const WatchSettingsStarted()),
    child: this,
  );
  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('features.watchSettings.title'.tr()),
        actions: [
          Semantics(
            identifier: 'watch_settings_refresh',
            child: IconButton(
              key: const Key('watch_settings_refresh'),
              tooltip: 'features.watchSettings.refresh'.tr(),
              onPressed: () => context.read<WatchSettingsBloc>().add(
                const WatchSettingsRefresh(),
              ),
              icon: const Icon(Icons.refresh),
            ),
          ),
        ],
      ),
      body: AppContent(
        child: BlocBuilder<WatchSettingsBloc, WatchSettingsState>(
          builder: (context, state) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!state.ready) Text('features.watchSettings.notReady'.tr()),
                if (state.busy) const LinearProgressIndicator(),
                if (state.hasUnsent)
                  UnsentSettingsBanner(
                    onRetry: () => context.read<WatchSettingsBloc>().add(
                      const WatchSettingsRetried(),
                    ),
                  ),
                FilledButton.icon(
                  key: const Key('watch_settings_controls'),
                  icon: const Icon(Icons.tune),
                  label: Text(LocaleKeys.features_watchControls_title.tr()),
                  onPressed: () =>
                      context.router.push(const WatchControlsRoute()),
                ),
                if (state.failed)
                  Text(
                    'features.watchSettings.failed'.tr(),
                    semanticsLabel: 'features.watchSettings.failed'.tr(),
                  ),
                if (state.language case final language?)
                  _languageField(
                    context: context,
                    state: state,
                    language: language,
                  ),
                if (state.displayTime != null)
                  Text(
                    'features.watchSettings.displayTime'.tr(
                      namedArgs: {'seconds': '${state.displayTime}'},
                    ),
                  ),
                if (state.displayTime != null)
                  Semantics(
                    identifier: 'watch_settings_display_time',
                    child: DropdownButtonFormField<int>(
                      key: const Key('watch_settings_display_time'),
                      decoration: InputDecoration(
                        labelText: 'features.watchSettings.changeDisplayTime'
                            .tr(),
                      ),
                      items: List.generate(6, (index) => (index + 1) * 5)
                          .map(
                            (seconds) => DropdownMenuItem(
                              value: seconds,
                              child: Text(
                                'features.watchSettings.seconds'.tr(
                                  namedArgs: {'seconds': '$seconds'},
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: state.ready && !state.busy
                          ? (seconds) {
                              if (seconds != null) {
                                context.read<WatchSettingsBloc>().add(
                                  WatchSettingsDisplayTimeChanged(seconds),
                                );
                              }
                            }
                          : null,
                    ),
                  ),
                if (state.timeFormat != null)
                  Semantics(
                    identifier: 'watch_settings_time_format',
                    child: DropdownButtonFormField<int>(
                      key: const Key('watch_settings_time_format'),
                      initialValue: state.timeFormat,
                      decoration: InputDecoration(
                        labelText: 'features.watchSettings.timeFormat'.tr(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 0,
                          child: Text('features.watchSettings.twelveHour'.tr()),
                        ),
                        DropdownMenuItem(
                          value: 1,
                          child: Text(
                            'features.watchSettings.twentyFourHour'.tr(),
                          ),
                        ),
                      ],
                      onChanged: state.ready && !state.busy
                          ? (value) {
                              if (value != null) {
                                context.read<WatchSettingsBloc>().add(
                                  WatchSettingsTimeFormatChanged(value),
                                );
                              }
                            }
                          : null,
                    ),
                  ),
                if (state.units != null)
                  Semantics(
                    identifier: 'watch_settings_units',
                    child: DropdownButtonFormField<int>(
                      key: const Key('watch_settings_units'),
                      initialValue: state.units,
                      decoration: InputDecoration(
                        labelText: 'features.watchSettings.units'.tr(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 0,
                          child: Text('features.watchSettings.metric'.tr()),
                        ),
                        DropdownMenuItem(
                          value: 1,
                          child: Text('features.watchSettings.imperial'.tr()),
                        ),
                      ],
                      onChanged: state.ready && !state.busy
                          ? (value) {
                              if (value != null) {
                                context.read<WatchSettingsBloc>().add(
                                  WatchSettingsUnitsChanged(value),
                                );
                              }
                            }
                          : null,
                    ),
                  ),
                if (state.goal != null) ...[
                  Text(
                    'features.watchSettings.stepGoal'.tr(),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    'features.watchSettings.currentGoal'.tr(
                      namedArgs: {'steps': '${state.goal}'},
                    ),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    identifier: 'watch_settings_step_goal',
                    child: DropdownButtonFormField<int>(
                      key: const Key('watch_settings_step_goal'),
                      decoration: InputDecoration(
                        labelText: 'features.watchSettings.changeGoal'.tr(),
                      ),
                      items: List.generate(50, (index) => (index + 1) * 1000)
                          .map(
                            (steps) => DropdownMenuItem(
                              value: steps,
                              child: Text('$steps'),
                            ),
                          )
                          .toList(),
                      onChanged: state.ready && !state.busy
                          ? (steps) {
                              if (steps != null) {
                                context.read<WatchSettingsBloc>().add(
                                  WatchSettingsGoalChanged(steps),
                                );
                              }
                            }
                          : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _languageField({
    required BuildContext context,
    required WatchSettingsState state,
    required ({int current, Set<int> supported}) language,
  }) {
    final choices = language.supported
        .where((value) => value < _languageNames.length)
        .toList();
    if (!choices.contains(language.current)) {
      return Text(
        'features.watchSettings.languageCode'.tr(
          namedArgs: {'code': '${language.current}'},
        ),
      );
    }
    return Semantics(
      identifier: 'watch_settings_language',
      child: DropdownButtonFormField<int>(
        key: ValueKey(('watch_settings_language', language.current)),
        initialValue: language.current,
        decoration: InputDecoration(
          labelText: 'features.watchSettings.watchLanguage'.tr(),
        ),
        items: [
          for (final value in choices)
            DropdownMenuItem(value: value, child: Text(_languageNames[value])),
        ],
        onChanged: state.ready && !state.busy
            ? (value) {
                if (value != null) {
                  context.read<WatchSettingsBloc>().add(
                    WatchSettingsLanguageChanged(value: value),
                  );
                }
              }
            : null,
      ),
    );
  }
}
