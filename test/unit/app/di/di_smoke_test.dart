import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:ultima_companion/app/background/app_services.dart';
import 'package:ultima_companion/app/background/watch_background_sync.dart';
import 'package:ultima_companion/app/di/service_locator.dart';
import 'package:ultima_companion/core/network/api_client.dart';
import 'package:ultima_companion/core/services/analytics/domain/analytics_service.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/call_monitor.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/notification_capture.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_face_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_keep_alive.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_session.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_transport.dart';
import 'package:ultima_companion/core/session/session.dart';
import 'package:ultima_companion/core/storage/encrypted_hive_store.dart';
import 'package:ultima_companion/core/storage/key_value_stores.dart';
import 'package:ultima_companion/features/app_settings/presentation/bloc/locale_cubit.dart';
import 'package:ultima_companion/features/permission/domain/repositories/permission_repository.dart';
import 'package:ultima_companion/features/permission/presentation/bloc/permission_bloc.dart';
import 'package:ultima_companion/features/permission/presentation/routes/permission_gate.dart';
import 'package:ultima_companion/features/phone_events/domain/repositories/phone_events_repository.dart';
import 'package:ultima_companion/features/phone_events/presentation/bloc/phone_events_bloc.dart';
import 'package:ultima_companion/features/watch_connection/domain/repositories/watch_connection_repository.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/watch_faces_bloc.dart';
import 'package:ultima_companion/features/watch_test/presentation/bloc/watch_log_cubit.dart';
import 'package:ultima_companion/features/watch_test/presentation/bloc/watch_test_bloc.dart';

void main() {
  final locator = GetIt.asNewInstance();

  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await configureInjection(locator: locator);
  });

  tearDownAll(() => locator.reset());

  test('core infrastructure resolves', () {
    expect(locator<IApiClient>(), isNotNull);
    expect(locator<ISecureStore>(), isNotNull);
    expect(locator<IPreferencesStore>(), isNotNull);
    expect(locator<EncryptedHiveStore>(), isNotNull);
    expect(locator<IAnalyticsService>(), isNotNull);
    expect(locator<ITokenStore>(), isNotNull);
    expect(locator<ISessionManager>(), isNotNull);
  });

  test('watch link and phone capture resolve through their interfaces', () {
    expect(locator<IWatchTransport>(), isNotNull);
    expect(locator<IWatchProtocol>(), isNotNull);
    expect(locator<IWatchSession>(), isNotNull);
    expect(locator<IWatchFaceProtocol>(), isNotNull);
    expect(locator<IWatchKeepAlive>(), isNotNull);
    expect(locator<INotificationCapture>(), isNotNull);
    expect(locator<ICallMonitor>(), isNotNull);
  });

  test('watch features resolve', () {
    final connection = locator<WatchConnectionBloc>();
    final phoneEvents = locator<PhoneEventsBloc>();
    addTearDown(connection.close);
    addTearDown(phoneEvents.close);
    final test = locator<WatchTestBloc>();
    final log = locator<WatchLogCubit>();
    final faces = locator<WatchFacesBloc>();
    addTearDown(test.close);
    addTearDown(log.close);
    addTearDown(faces.close);
    expect(locator<IWatchConnectionRepository>(), isNotNull);
    expect(locator<IPhoneEventsRepository>(), isNotNull);
  });

  test('background services resolve once and share their blocs', () {
    final services = locator<AppServices>();
    addTearDown(services.connection.close);
    addTearDown(services.phoneEvents.close);
    addTearDown(services.weather.close);
    expect(locator<AppServices>(), same(services));
    expect(locator<WatchBackgroundSync>(), isNotNull);
  });

  test('permission module resolves', () {
    expect(locator<IPermissionRepository>(), isNotNull);
    expect(locator<PermissionGate>(), isNotNull);
    expect(locator<PermissionBloc>(), isNotNull);
  });

  test('presentation roots resolve', () {
    expect(locator<RootStackRouter>(), isNotNull);
    final locale = locator<LocaleCubit>(param1: const Locale('en', 'GB'));
    addTearDown(locale.close);
    expect(locale.state.currentLocale, const Locale('en', 'GB'));
  });
}
