import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/config/constants/gen/locale_keys.g.dart';
import 'package:ultima_companion/features/camera_remote/presentation/bloc/camera_remote_cubit.dart';
import 'package:ultima_companion/features/camera_remote/presentation/enums/camera_remote_result.dart';

void main() {
  test('an offline watch outranks the last photo result', () {
    const state = CameraRemoteState(result: CameraRemoteResult.saved);

    expect(
      state.noteKey(connected: false),
      LocaleKeys.features_cameraRemote_noWatch,
    );
    expect(
      state.noteKey(connected: true),
      LocaleKeys.features_cameraRemote_saved,
    );
  });

  test(
    'a watch that refused the shutter view falls back to the offline note',
    () {
      const state = CameraRemoteState(watchReady: false);

      expect(
        state.noteKey(connected: true),
        LocaleKeys.features_cameraRemote_noWatch,
      );
      expect(
        const CameraRemoteState().noteKey(connected: true),
        LocaleKeys.features_cameraRemote_hint,
      );
    },
  );
}
