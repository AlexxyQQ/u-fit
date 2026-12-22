import '../../../../core/error/typedef.dart';

abstract interface class ICameraRemoteRepository {
  Stream<void> get shutterPresses;

  ResultFuture<void> setWatchView({required bool open});

  ResultFuture<void> savePhoto({required String path});
}
