import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/permission/domain/enums/app_permission.dart';
import 'package:ultima_companion/features/permission/domain/enums/app_permission_status.dart';
import 'package:ultima_companion/features/permission/domain/repositories/permission_repository.dart';
import 'package:ultima_companion/features/permission/domain/repositories/permission_skip_repository.dart';
import 'package:ultima_companion/features/permission/domain/usecases/check_permission_use_case.dart';
import 'package:ultima_companion/features/permission/domain/usecases/is_permission_skipped_use_case.dart';
import 'package:ultima_companion/features/permission/presentation/routes/permission_gate.dart';

class _MockPermissionRepository extends Mock implements IPermissionRepository {}

class _MockSkipRepository extends Mock implements IPermissionSkipRepository {}

void main() {
  late _MockPermissionRepository permissions;
  late _MockSkipRepository skips;
  late PermissionGate gate;

  const camera = AppPermission.camera;

  setUp(() {
    permissions = _MockPermissionRepository();
    skips = _MockSkipRepository();
    gate = PermissionGate(
      check: CheckPermissionUseCase(repository: permissions),
      isSkipped: IsPermissionSkippedUseCase(repository: skips),
    );
    when(() => skips.isSkipped(permission: camera)).thenReturn(false);
  });

  void stubStatus(AppPermissionStatus status) => when(
    () => permissions.check(permission: camera),
  ).thenAnswer((_) async => Right(status));

  test('granted: proceed', () async {
    stubStatus(AppPermissionStatus.granted);
    expect(await gate.canProceed(permission: camera), isTrue);
  });

  test('limited: proceed', () async {
    stubStatus(AppPermissionStatus.limited);
    expect(await gate.canProceed(permission: camera), isTrue);
  });

  test('denied and not skipped: blocked', () async {
    stubStatus(AppPermissionStatus.denied);
    expect(await gate.canProceed(permission: camera), isFalse);
  });

  test('skipped: proceed without querying the OS', () async {
    when(() => skips.isSkipped(permission: camera)).thenReturn(true);
    expect(await gate.canProceed(permission: camera), isTrue);
    verifyNever(() => permissions.check(permission: camera));
  });

  test('skipped but allowIfSkipped=false: uses the real status', () async {
    when(() => skips.isSkipped(permission: camera)).thenReturn(true);
    stubStatus(AppPermissionStatus.denied);
    expect(
      await gate.canProceed(permission: camera, allowIfSkipped: false),
      isFalse,
    );
  });

  test('failure: blocked', () async {
    when(
      () => permissions.check(permission: camera),
    ).thenAnswer((_) async => const Left(Failure.unknown()));
    expect(await gate.canProceed(permission: camera), isFalse);
  });
}
