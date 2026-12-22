import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/presentation/design/enums/seed_preset.dart';
import '../../../../core/services/logger/data/app_logger.dart';
import '../../domain/usecases/get_app_preferences_use_case.dart';
import '../../domain/usecases/set_seed_color_use_case.dart';
import '../../domain/usecases/set_sound_on_use_case.dart';

part 'theme_state.dart';

@injectable
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit({
    required GetAppPreferencesUseCase getPreferences,
    required SetSeedColorUseCase setSeedColor,
    required SetSoundOnUseCase setSoundOn,
  }) : _setSeedColor = setSeedColor,
       _setSoundOn = setSoundOn,
       super(_initial(getPreferences: getPreferences));

  final SetSeedColorUseCase _setSeedColor;
  final SetSoundOnUseCase _setSoundOn;

  static ThemeState _initial({
    required GetAppPreferencesUseCase getPreferences,
  }) {
    final preferences = getPreferences();
    return ThemeState(
      seedColor: preferences.seedColor,
      soundOn: preferences.soundOn,
    );
  }

  Future<void> changeSeed({required int argb}) async {
    emit(state.copyWith(seedColor: argb));
    final result = await _setSeedColor(argb: argb);
    result.match(
      (failure) => AppLogger.warning(
        'Failed to persist the app colour (${failure.type.name})',
        name: 'ThemeCubit',
      ),
      (_) {},
    );
  }

  Future<void> setSoundOn({required bool value}) async {
    emit(state.copyWith(soundOn: value));
    final result = await _setSoundOn(value: value);
    result.match(
      (failure) => AppLogger.warning(
        'Failed to persist the sound setting (${failure.type.name})',
        name: 'ThemeCubit',
      ),
      (_) {},
    );
  }
}
