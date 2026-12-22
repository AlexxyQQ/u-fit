import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../domain/usecases/observe_shutter_use_case.dart';
import '../../domain/usecases/save_photo_use_case.dart';
import '../../domain/usecases/set_watch_camera_view_use_case.dart';
import '../enums/camera_remote_result.dart';

part 'camera_remote_state.dart';

@injectable
class CameraRemoteCubit extends Cubit<CameraRemoteState> {
  CameraRemoteCubit({
    required ObserveShutterUseCase observeShutter,
    required SetWatchCameraViewUseCase setWatchView,
    required SavePhotoUseCase savePhoto,
  }) : _observeShutter = observeShutter,
       _setWatchView = setWatchView,
       _savePhoto = savePhoto,
       super(const CameraRemoteState());

  final ObserveShutterUseCase _observeShutter;
  final SetWatchCameraViewUseCase _setWatchView;
  final SavePhotoUseCase _savePhoto;
  StreamSubscription<void>? _shutter;

  Future<void> start() async {
    _shutter ??= _observeShutter().listen(
      (_) => emit(state.copyWith(watchPresses: state.watchPresses + 1)),
      onError: addError,
    );
    final result = await _setWatchView(open: true);
    if (!isClosed) {
      emit(state.copyWith(watchReady: result.isRight()));
    }
  }

  Future<void> save({required String? path}) async {
    final saved = path != null && (await _savePhoto(path: path)).isRight();
    if (!isClosed) {
      emit(
        state.copyWith(
          result: saved ? CameraRemoteResult.saved : CameraRemoteResult.failed,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _shutter?.cancel();
    await _setWatchView(open: false);
    return super.close();
  }
}
