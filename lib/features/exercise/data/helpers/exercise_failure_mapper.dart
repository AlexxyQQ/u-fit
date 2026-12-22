import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/error/failure.dart';

abstract final class ExerciseFailureMapper {
  static const int tooShortStatus = 422;

  static Failure map({required Failure failure, String? fallbackKey}) =>
      Failure(
        messageKey: messageKey(failure: failure, fallbackKey: fallbackKey),
        serverMessage: failure.serverMessage,
        type: failure.type,
        statusCode: failure.statusCode,
      );

  static String messageKey({required Failure failure, String? fallbackKey}) =>
      switch (failure.type) {
        FailureType.validation when failure.statusCode == tooShortStatus =>
          LocaleKeys.features_exercise_toast_tooShort,
        FailureType.notFound => LocaleKeys.features_exercise_toast_notFound,
        FailureType.permission =>
          LocaleKeys.features_exercise_toast_locationOff,
        FailureType.unknown => fallbackKey ?? failure.messageKey,
        _ => failure.messageKey,
      };
}
