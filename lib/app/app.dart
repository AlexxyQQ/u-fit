import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../core/presentation/feedback/feedback_scope.dart';
import '../core/services/feedback/domain/feedback_service.dart';

import '../features/app_settings/presentation/bloc/locale_cubit.dart';
import '../features/app_settings/presentation/bloc/theme_cubit.dart';
import 'providers/global_bloc_providers.dart';
import 'theme/app_theme.dart';

class App extends StatefulWidget {
  const App({
    required this.router,
    required this.navigatorObservers,
    super.key,
  });

  final RootStackRouter router;

  final NavigatorObserversBuilder navigatorObservers;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final RouterConfig<UrlState> _routerConfig = widget.router.config(
    navigatorObservers: widget.navigatorObservers,
  );

  @override
  Widget build(BuildContext context) {
    return GlobalBlocProvider(
      child: BlocListener<LocaleCubit, LocaleState>(
        listenWhen: (previous, current) =>
            previous.currentLocale != current.currentLocale,
        listener: (context, state) => context.setLocale(state.currentLocale),
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, theme) => MaterialApp.router(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            theme: AppTheme.buildTheme(
              brightness: Brightness.light,
              seed: Color(theme.seed),
            ),
            darkTheme: AppTheme.buildTheme(
              brightness: Brightness.dark,
              seed: Color(theme.seed),
            ),
            routerConfig: _routerConfig,
            builder: (context, child) => FeedbackScope(
              service: context.read<GetIt>()<IFeedbackService>(),
              sound: theme.soundOn,
              child: child!,
            ),
          ),
        ),
      ),
    );
  }
}
