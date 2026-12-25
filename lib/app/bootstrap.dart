import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../config/constants/locales/app_locales.dart';
import '../config/env/app_env.dart';
import '../core/error/guard_error_hook.dart';
import '../core/services/analytics/domain/analytics_service.dart';
import '../core/services/analytics/presentation/analytics_lifecycle_observer.dart';
import '../core/services/logger/data/app_logger.dart';
import '../core/services/logger/data/logger_service.dart';
import '../core/services/watch_link/domain/watch_write_breaker.dart';

import '../core/session/session.dart';
import '../features/app_settings/domain/usecases/get_app_preferences_use_case.dart';
import '../features/drive_backup/domain/usecases/recover_interrupted_restore_use_case.dart';
import '../features/drive_backup/presentation/observers/drive_auto_backup_observer.dart';
import 'background/app_services.dart';
import 'di/service_locator.dart';
import 'error/app_error_reporter.dart';
import 'observers/app_bloc_observer.dart';

abstract final class Bootstrap {
  static Future<void> run({
    required FutureOr<Widget> Function(GetIt locator) builder,
    Future<void> Function()? initializers,
    ILoggerService? logger,
  }) async {
    final locator = GetIt.asNewInstance();
    final appLogger = logger ?? LoggerService.platformDefault();
    final errors = AppErrorReporter(
      logger: appLogger,
      analytics: () => locator.isRegistered<IAnalyticsService>()
          ? locator<IAnalyticsService>()
          : null,
    );
    await runZonedGuarded(
      () async {
        WidgetsFlutterBinding.ensureInitialized();
        errors.install();
        Bloc.observer = const AppBlocObserver();
        AppEnv.validate();

        await EasyLocalization.ensureInitialized();

        await initializers?.call();

        await configureInjection(locator: locator);
        AppLifecycleListener(
          onDetach: () => unawaited(locator<IWatchWriteBreaker>().settle()),
        );
        await locator<RecoverInterruptedRestoreUseCase>()();
        final session = locator<ISessionManager>();
        await session.restore();

        final analytics = locator<IAnalyticsService>();
        await analytics.initialize();
        locator<AnalyticsLifecycleObserver>().install();
        session.registerLogoutHook(hook: analytics.clearIdentity);
        if (session.status == SessionStatus.unauthenticated) {
          await analytics.clearIdentity();
        }

        locator<DriveAutoBackupObserver>().install();
        locator<AppServices>().start();

        final startLocale = AppLocales.resolveStart(
          savedTag: locator<GetAppPreferencesUseCase>()().localeTag,
          deviceLocale: PlatformDispatcher.instance.locale,
        );

        runApp(
          EasyLocalization(
            supportedLocales: AppLocales.appLocales,
            // ignore: avoid_hardcoded_strings_in_widgets
            path: 'assets/translations',
            fallbackLocale: AppLocales.fallback,
            startLocale: startLocale,
            saveLocale: false,
            useFallbackTranslations: true,
            child: RepositoryProvider<GetIt>.value(
              value: locator,
              child: await builder(locator),
            ),
          ),
        );
      },
      errors.onZoneError,
      zoneValues: {AppLogger: appLogger, GuardErrorHook: errors.onGuardError},
    );
  }
}
