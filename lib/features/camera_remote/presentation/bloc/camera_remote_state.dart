part of 'camera_remote_cubit.dart';

class CameraRemoteState extends Equatable {
  const CameraRemoteState({
    this.watchPresses = 0,
    this.watchReady = true,
    this.result = CameraRemoteResult.none,
  });

  final int watchPresses;
  final bool watchReady;
  final CameraRemoteResult result;

  bool linked({required bool connected}) => connected && watchReady;

  String noteKey({required bool connected}) => !connected
      ? LocaleKeys.features_cameraRemote_noWatch
      : switch (result) {
          CameraRemoteResult.saved => LocaleKeys.features_cameraRemote_saved,
          CameraRemoteResult.failed => LocaleKeys.features_cameraRemote_failed,
          CameraRemoteResult.none =>
            watchReady
                ? LocaleKeys.features_cameraRemote_hint
                : LocaleKeys.features_cameraRemote_noWatch,
        };

  CameraRemoteState copyWith({
    int? watchPresses,
    bool? watchReady,
    CameraRemoteResult? result,
  }) => CameraRemoteState(
    watchPresses: watchPresses ?? this.watchPresses,
    watchReady: watchReady ?? this.watchReady,
    result: result ?? this.result,
  );

  @override
  List<Object?> get props => [watchPresses, watchReady, result];
}
