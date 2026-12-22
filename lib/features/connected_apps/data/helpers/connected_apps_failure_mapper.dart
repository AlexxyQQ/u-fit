import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/error/failure.dart';

abstract final class ConnectedAppsFailureMapper {
  static const int appleHealthEntitlement = 451;
  static const int appleHealthUnavailable = 412;

  static Failure map({required Failure failure}) => Failure(
    messageKey: messageKey(failure: failure),
    serverMessage: failure.serverMessage,
    type: failure.type,
    statusCode: failure.statusCode,
  );

  static String messageKey({required Failure failure}) =>
      switch (failure.type) {
        FailureType.validation => switch (failure.statusCode) {
          appleHealthEntitlement =>
            LocaleKeys.features_connectedApps_errors_appleHealthEntitlement,
          appleHealthUnavailable =>
            LocaleKeys.features_connectedApps_errors_appleHealthUnavailable,
          _ => failure.messageKey,
        },
        FailureType.permission =>
          LocaleKeys.features_connectedApps_errors_permissionDenied,
        _ => failure.messageKey,
      };
}
