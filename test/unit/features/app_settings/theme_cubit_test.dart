import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/presentation/design/enums/seed_preset.dart';
import 'package:ultima_companion/features/app_settings/data/repositories/app_preferences_repository_impl.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/get_app_preferences_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_seed_color_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_sound_on_use_case.dart';
import 'package:ultima_companion/features/app_settings/presentation/bloc/theme_cubit.dart';

import '../../../helpers/in_memory_preferences_store.dart';

void main() {
  late InMemoryPreferencesStore store;

  ThemeCubit build() {
    final repository = AppPreferencesRepositoryImpl(store: store);
    return ThemeCubit(
      getPreferences: GetAppPreferencesUseCase(repository: repository),
      setSeedColor: SetSeedColorUseCase(repository: repository),
      setSoundOn: SetSoundOnUseCase(repository: repository),
    );
  }

  setUp(() => store = InMemoryPreferencesStore());

  test('starts orange and keeps the chosen colour across restarts', () async {
    final cubit = build();
    expect(cubit.state.seed, SeedPreset.orange.argb);

    await cubit.changeSeed(argb: SeedPreset.blue.argb);

    expect(build().state.seed, SeedPreset.blue.argb);
  });

  test('a damaged stored colour falls back to orange', () {
    store.values[AppPreferencesRepositoryImpl.seedColorKey] = 'blue';

    expect(build().state.seed, SeedPreset.orange.argb);
  });

  test('sounds start on and stay off once turned off', () async {
    final cubit = build();
    expect(cubit.state.soundOn, isTrue);

    await cubit.setSoundOn(value: false);
    await cubit.changeSeed(argb: SeedPreset.blue.argb);

    final restarted = build().state;
    expect(restarted.soundOn, isFalse);
    expect(restarted.seed, SeedPreset.blue.argb);
  });
}
