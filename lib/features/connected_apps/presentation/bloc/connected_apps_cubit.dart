import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/typedef.dart';
import '../../domain/entities/connected_app_status.dart';
import '../../domain/entities/connected_apps_overview.dart';
import '../../domain/entities/strava_auth_request.dart';
import '../../domain/enums/connected_app_kind.dart';
import '../../domain/params/connect_app_params.dart';
import '../../domain/usecases/connect_app_use_case.dart';
import '../../domain/usecases/disconnect_app_use_case.dart';
import '../../domain/usecases/export_health_data_use_case.dart';
import '../../domain/usecases/get_connected_apps_use_case.dart';
import '../../domain/usecases/prepare_strava_auth_use_case.dart';
import '../../domain/usecases/sync_connected_app_use_case.dart';
import '../enums/connected_app_kind_content.dart';
import '../enums/connected_apps_notice.dart';
import '../enums/connected_apps_operation.dart';

part 'connected_apps_state.dart';

@injectable
class ConnectedAppsCubit extends Cubit<ConnectedAppsState> {
  ConnectedAppsCubit({
    required GetConnectedAppsUseCase getConnectedApps,
    required PrepareStravaAuthUseCase prepareStravaAuth,
    required ConnectAppUseCase connectApp,
    required DisconnectAppUseCase disconnectApp,
    required SyncConnectedAppUseCase syncConnectedApp,
    required ExportHealthDataUseCase exportHealthData,
  }) : _getConnectedApps = getConnectedApps,
       _prepareStravaAuth = prepareStravaAuth,
       _connectApp = connectApp,
       _disconnectApp = disconnectApp,
       _syncConnectedApp = syncConnectedApp,
       _exportHealthData = exportHealthData,
       super(ConnectedAppsState(overview: ConnectedAppsOverview.initial())) {
    unawaited(load());
  }

  final GetConnectedAppsUseCase _getConnectedApps;
  final PrepareStravaAuthUseCase _prepareStravaAuth;
  final ConnectAppUseCase _connectApp;
  final DisconnectAppUseCase _disconnectApp;
  final SyncConnectedAppUseCase _syncConnectedApp;
  final ExportHealthDataUseCase _exportHealthData;

  Future<void> load() async {
    emit(
      ConnectedAppsState(
        overview: state.overview,
        operation: ConnectedAppsOperation.loading,
      ),
    );
    final result = await _getConnectedApps();
    if (isClosed) {
      return;
    }
    emit(
      result.fold(
        (failure) =>
            ConnectedAppsState(overview: state.overview, failure: failure),
        (overview) => ConnectedAppsState(overview: overview),
      ),
    );
  }

  Future<StravaAuthRequest?> prepareStravaAuth({
    String? clientId,
    String? clientSecret,
  }) async {
    final result = await _prepareStravaAuth(
      clientId: clientId,
      clientSecret: clientSecret,
    );
    if (isClosed) {
      return null;
    }
    return result.fold((failure) {
      emit(ConnectedAppsState(overview: state.overview, failure: failure));
      return null;
    }, (request) => request);
  }

  Future<void> connect({
    required ConnectedAppKind kind,
    String? authorizationCode,
    String? clientId,
    String? clientSecret,
  }) => _runOverview(
    operation: ConnectedAppsOperation.connecting,
    kind: kind,
    notice: ConnectedAppsNotice.connected,
    action: () => _connectApp(
      params: ConnectAppParams(
        kind: kind,
        authorizationCode: authorizationCode,
        clientId: clientId,
        clientSecret: clientSecret,
      ),
    ),
  );

  Future<void> sync({required ConnectedAppKind kind}) => _runOverview(
    operation: ConnectedAppsOperation.syncing,
    kind: kind,
    notice: ConnectedAppsNotice.synced,
    action: () => _syncConnectedApp(kind: kind),
  );

  Future<void> disconnect({required ConnectedAppKind kind}) => _runOverview(
    operation: ConnectedAppsOperation.disconnecting,
    kind: kind,
    notice: ConnectedAppsNotice.disconnected,
    action: () => _disconnectApp(kind: kind),
  );

  Future<void> exportCsv() async {
    if (state.busy) {
      return;
    }
    emit(
      ConnectedAppsState(
        overview: state.overview,
        operation: ConnectedAppsOperation.exporting,
      ),
    );
    final result = await _exportHealthData();
    if (isClosed) {
      return;
    }
    emit(
      result.fold(
        (failure) => ConnectedAppsState(
          overview: state.overview,
          failure: failure.type == FailureType.cancelled ? null : failure,
        ),
        (path) => ConnectedAppsState(
          overview: state.overview,
          notice: path == null ? null : ConnectedAppsNotice.exported,
        ),
      ),
    );
  }

  Future<void> _runOverview({
    required ConnectedAppsOperation operation,
    required ConnectedAppKind kind,
    required ConnectedAppsNotice notice,
    required ResultFuture<ConnectedAppsOverview> Function() action,
  }) async {
    if (state.busy) {
      return;
    }
    emit(
      ConnectedAppsState(
        overview: state.overview,
        operation: operation,
        activeKind: kind,
      ),
    );
    final result = await action();
    if (isClosed) {
      return;
    }
    emit(
      result.fold(
        (failure) => ConnectedAppsState(
          overview: state.overview,
          failure: failure.type == FailureType.cancelled ? null : failure,
        ),
        (overview) => ConnectedAppsState(overview: overview, notice: notice),
      ),
    );
  }
}
