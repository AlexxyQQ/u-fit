import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@module
abstract class ConnectedAppsModule {
  @Named('stravaDio')
  @lazySingleton
  Dio get stravaDio => Dio(
    BaseOptions(
      baseUrl: 'https://www.strava.com',
      connectTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
}
