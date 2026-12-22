import 'package:injectable/injectable.dart';

import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/services/phone_capture/domain/phone_controls.dart';
import '../../../../core/services/watch_link/domain/entities/watch_protocol_event.dart';
import '../../../../core/services/watch_link/domain/watch_protocol.dart';
import '../../domain/repositories/camera_remote_repository.dart';

@LazySingleton(as: ICameraRemoteRepository)
class CameraRemoteRepositoryImpl implements ICameraRemoteRepository {
  const CameraRemoteRepositoryImpl({
    required IWatchProtocol protocol,
    required IPhoneControls controls,
  }) : _protocol = protocol,
       _controls = controls;

  final IWatchProtocol _protocol;
  final IPhoneControls _controls;

  @override
  Stream<void> get shutterPresses =>
      _protocol.events.where((event) => event is WatchShutterPressed);

  @override
  ResultFuture<void> setWatchView({required bool open}) =>
      guard(() => _protocol.setCameraView(open: open));

  @override
  ResultFuture<void> savePhoto({required String path}) =>
      guard(() => _controls.savePhoto(path: path));
}
