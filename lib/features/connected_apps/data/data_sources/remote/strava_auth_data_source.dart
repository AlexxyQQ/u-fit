import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../../config/env/app_env.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../../../core/network/dio_exception_mapper.dart';
import '../../../domain/entities/strava_auth_request.dart';
import '../../models/strava_credentials.dart';
import '../../models/strava_tokens.dart';
import '../local/connected_apps_preferences.dart';

@lazySingleton
class StravaAuthDataSource {
  StravaAuthDataSource({
    @Named('stravaDio') required Dio dio,
    required ConnectedAppsPreferences preferences,
    @ignoreParam String? envClientId,
    @ignoreParam String? envClientSecret,
  }) : _dio = dio,
       _preferences = preferences,
       _envClientId = envClientId ?? AppEnv.stravaClientId,
       _envClientSecret = envClientSecret ?? AppEnv.stravaClientSecret;

  static const String redirectUri = 'ufit://strava-callback';
  static const String authorizeBaseUrl =
      'https://www.strava.com/oauth/mobile/authorize';
  static const String tokenPath = '/oauth/token';
  static const String deauthorizePath = '/oauth/deauthorize';
  static const String scope = 'read,activity:write';

  final Dio _dio;
  final ConnectedAppsPreferences _preferences;
  final String _envClientId;
  final String _envClientSecret;

  Future<StravaCredentials?> resolveCredentials({
    String? clientId,
    String? clientSecret,
  }) async {
    if (clientId != null && clientSecret != null) {
      final provided = StravaCredentials(
        clientId: clientId.trim(),
        clientSecret: clientSecret.trim(),
      );
      if (provided.isValid) {
        await _preferences.saveStravaCredentials(credentials: provided);
        return provided;
      }
    }
    final envCredentials = StravaCredentials(
      clientId: _envClientId.trim(),
      clientSecret: _envClientSecret.trim(),
    );
    if (envCredentials.isValid) {
      return envCredentials;
    }
    return _preferences.readStravaCredentials();
  }

  Future<StravaAuthRequest?> buildAuthRequest({
    String? clientId,
    String? clientSecret,
  }) async {
    final credentials = await resolveCredentials(
      clientId: clientId,
      clientSecret: clientSecret,
    );
    if (credentials == null) {
      return null;
    }
    final authorizeUri = Uri.parse(authorizeBaseUrl).replace(
      queryParameters: {
        'client_id': credentials.clientId,
        'redirect_uri': redirectUri,
        'response_type': 'code',
        'approval_prompt': 'auto',
        'scope': scope,
      },
    );
    return StravaAuthRequest(
      authorizeUrl: authorizeUri.toString(),
      redirectUri: redirectUri,
      clientId: credentials.clientId,
      clientSecret: credentials.clientSecret,
    );
  }

  Future<StravaTokens> exchangeCode({
    required String code,
    required StravaCredentials credentials,
  }) => _map(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      tokenPath,
      data: {
        'client_id': credentials.clientId,
        'client_secret': credentials.clientSecret,
        'code': code.trim(),
        'grant_type': 'authorization_code',
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    final tokens = _parseTokens(body: response.data);
    await _preferences.saveStravaTokens(tokens: tokens);
    return tokens;
  });

  Future<String> validAccessToken({DateTime? now}) async {
    final current = await _preferences.readStravaTokens();
    if (current == null) {
      throw const UnauthorizedException(debugMessage: 'strava_tokens_missing');
    }
    final clock = now ?? DateTime.now().toUtc();
    if (!current.isExpired(now: clock)) {
      return current.accessToken;
    }
    final credentials = await resolveCredentials();
    if (credentials == null) {
      throw const UnauthorizedException(
        debugMessage: 'strava_credentials_missing',
      );
    }
    final refreshed = await _map(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        tokenPath,
        data: {
          'client_id': credentials.clientId,
          'client_secret': credentials.clientSecret,
          'grant_type': 'refresh_token',
          'refresh_token': current.refreshToken,
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      final tokens = _parseTokens(
        body: response.data,
        fallbackAthleteName: current.athleteName,
      );
      await _preferences.saveStravaTokens(tokens: tokens);
      return tokens;
    });
    return refreshed.accessToken;
  }

  Future<void> deauthorize() async {
    final current = await _preferences.readStravaTokens();
    if (current != null) {
      try {
        await _dio.post<void>(
          deauthorizePath,
          data: {'access_token': current.accessToken},
          options: Options(contentType: Headers.formUrlEncodedContentType),
        );
      } on DioException catch (error) {
        final status = error.response?.statusCode;
        if (status != 401 && status != 403) {
          throw mapDioException(exception: error);
        }
      }
    }
    await _preferences.clearStravaTokens();
  }

  StravaTokens _parseTokens({
    required Map<String, dynamic>? body,
    String? fallbackAthleteName,
  }) {
    final accessToken = body?['access_token'];
    final refreshToken = body?['refresh_token'];
    final expiresAt = body?['expires_at'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty ||
        expiresAt is! num) {
      throw const ParseException(debugMessage: 'strava_token_response');
    }
    return StravaTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        expiresAt.toInt() * 1000,
        isUtc: true,
      ),
      athleteName: _athleteName(body: body) ?? fallbackAthleteName,
    );
  }

  String? _athleteName({required Map<String, dynamic>? body}) {
    final athlete = body?['athlete'];
    if (athlete is! Map<String, dynamic>) {
      return null;
    }
    final first = athlete['firstname'];
    final last = athlete['lastname'];
    final parts = [
      if (first is String && first.trim().isNotEmpty) first.trim(),
      if (last is String && last.trim().isNotEmpty) last.trim(),
    ];
    if (parts.isNotEmpty) {
      return parts.join(' ');
    }
    final username = athlete['username'];
    if (username is String && username.trim().isNotEmpty) {
      return username.trim();
    }
    return null;
  }

  Future<T> _map<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw mapDioException(exception: error);
    }
  }
}
