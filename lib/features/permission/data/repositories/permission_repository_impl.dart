import 'package:injectable/injectable.dart';

import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';

import '../../domain/enums/app_permission.dart';
import '../../domain/enums/app_permission_status.dart';
import '../../domain/repositories/permission_repository.dart';
import '../data_sources/permission_platform_data_source.dart';

@LazySingleton(as: IPermissionRepository)
class PermissionRepositoryImpl implements IPermissionRepository {
  PermissionRepositoryImpl({required IPermissionPlatformDataSource platform})
    : _platform = platform;

  final IPermissionPlatformDataSource _platform;

  @override
  ResultFuture<AppPermissionStatus> check({
    required AppPermission permission,
  }) => guard(() async {
    return _platform.status(permission: permission);
  });

  @override
  ResultFuture<AppPermissionStatus> request({
    required AppPermission permission,
  }) => guard(() async {
    return _platform.request(permission: permission);
  });

  @override
  ResultFuture<bool> openSettings() => guard(_platform.openAppSettings);

  @override
  ResultFuture<bool> isLocationServiceEnabled() =>
      guard(_platform.isLocationServiceEnabled);

  @override
  ResultFuture<bool> openLocationSettings() =>
      guard(_platform.openLocationSettings);
}
