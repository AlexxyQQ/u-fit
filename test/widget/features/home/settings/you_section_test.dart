import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/features/about_you/presentation/bloc/about_you_cubit.dart';
import 'package:ultima_companion/features/app_settings/data/repositories/app_preferences_repository_impl.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/get_app_preferences_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_seed_color_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_sound_on_use_case.dart';
import 'package:ultima_companion/features/app_settings/presentation/bloc/theme_cubit.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/sections/you_section.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';

import '../../../../helpers/in_memory_preferences_store.dart';
import '../../../helpers/test_app.dart';

class _MockAbout extends MockCubit<AboutYouState> implements AboutYouCubit {}

class _MockWatch extends MockBloc<WatchConnectionEvent, WatchConnectionState>
    implements WatchConnectionBloc {}

void main() {
  setUpAll(loadTestTranslations);

  Future<void> pump(WidgetTester tester, {List<int>? profile}) async {
    final about = _MockAbout();
    when(
      () => about.state,
    ).thenReturn(AboutYouState(today: DateTime(2026), profile: profile));
    final watch = _MockWatch();
    when(() => watch.state).thenReturn(const WatchConnectionState());
    final preferences = AppPreferencesRepositoryImpl(
      store: InMemoryPreferencesStore(),
    );
    final theme = ThemeCubit(
      getPreferences: GetAppPreferencesUseCase(repository: preferences),
      setSeedColor: SetSeedColorUseCase(repository: preferences),
      setSoundOn: SetSoundOnUseCase(repository: preferences),
    );
    addTearDown(theme.close);
    final locator = GetIt.asNewInstance()
      ..registerFactory<AboutYouCubit>(() => about);
    await tester.pumpWidget(
      RepositoryProvider<GetIt>.value(
        value: locator,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeCubit>.value(value: theme),
            BlocProvider<WatchConnectionBloc>.value(value: watch),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: SingleChildScrollView(child: YouSettingsSection()),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('settings_group_you')));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the static detail without a profile', (tester) async {
    await pump(tester);
    expect(
      find.text('Height, weight and age for better estimates'),
      findsOneWidget,
    );
    expect(find.text('Music buttons'), findsOneWidget);
    expect(find.text('Experimental health estimates'), findsOneWidget);
    expect(find.text('Your colour'), findsOneWidget);
  });

  testWidgets('summarises the profile with BMI', (tester) async {
    await pump(tester, profile: [170, 65, 30, 0]);
    expect(find.text('BMI 22.5 · Healthy · 170 cm · 65 kg'), findsOneWidget);
  });
}
