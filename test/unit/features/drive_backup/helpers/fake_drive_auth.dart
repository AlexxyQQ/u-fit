import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/features/drive_backup/data/data_sources/remote/drive_auth_data_source.dart';

class FakeDriveAuth implements IDriveAuthDataSource {
  bool configured = true;
  String account = 'wearer@example.com';
  AppException? connectError;
  int issued = 0;
  int signOuts = 0;
  final List<String> cleared = [];
  final List<bool> interactiveRequests = [];

  @override
  bool get isConfigured => configured;

  @override
  String? email;

  @override
  Future<String?> restore() async => email;

  @override
  Future<String> connect() async {
    if (connectError case final error?) {
      throw error;
    }
    return email = account;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    email = null;
  }

  @override
  Future<String> accessToken({
    required bool interactive,
    required String account,
  }) async {
    interactiveRequests.add(interactive);
    return 'token${issued++}';
  }

  @override
  Future<void> clearToken({required String token}) async => cleared.add(token);
}
