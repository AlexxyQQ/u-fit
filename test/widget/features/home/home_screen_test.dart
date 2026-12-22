import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:ultima_companion/app/router/app_router.dart';
import 'package:ultima_companion/config/constants/paths/app_path.dart';
import 'package:ultima_companion/core/presentation/presentation_exports.dart';
import 'package:ultima_companion/core/services/navigation/presentation/navigation_service.dart';
import 'package:ultima_companion/features/app_settings/data/repositories/app_preferences_repository_impl.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/get_app_preferences_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_seed_color_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_sound_on_use_case.dart';
import 'package:ultima_companion/features/app_settings/presentation/bloc/theme_cubit.dart';
import 'package:ultima_companion/features/home/presentation/enums/dashboard_link.dart';

import '../../../helpers/in_memory_preferences_store.dart';
import '../../helpers/dashboard_harness.dart';
import '../../helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  late ThemeCubit theme;
  late AppRouter router;

  Future<void> pumpHome(WidgetTester tester, {String? path}) async {
    final preferences = AppPreferencesRepositoryImpl(
      store: InMemoryPreferencesStore(),
    );
    theme = ThemeCubit(
      getPreferences: GetAppPreferencesUseCase(repository: preferences),
      setSeedColor: SetSeedColorUseCase(repository: preferences),
      setSoundOn: SetSoundOnUseCase(repository: preferences),
    );
    addTearDown(theme.close);
    router = AppRouter();
    await NavigationService(
      router: router,
    ).navigateToPath(path: path ?? AppPaths.home);
    final harness = DashboardHarness();
    await tester.pumpWidget(
      BlocProvider<ThemeCubit>.value(
        value: theme,
        child: harness.wrap(
          routerApp(
            router.config(),
            locator: harness.register(GetIt.asNewInstance()),
            still: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool selected(WidgetTester tester, int index) =>
      tester
          .getSemantics(find.byKey(Key('home_tab_$index')))
          .getSemanticsData()
          .flagsCollection
          .isSelected ==
      Tristate.isTrue;

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
  }

  testWidgets('opens on the watch tab and the dock switches pages', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpHome(tester);
    expect(find.byKey(const Key('home_title')), findsOneWidget);
    expect(find.byKey(const Key('home_open_watch_button')), findsOneWidget);
    expect(selected(tester, 0), isTrue);

    await tester.tap(find.byKey(const Key('home_tab_2')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('exercise_title')), findsOneWidget);
    expect(find.text('Workouts arrive in a later update.'), findsOneWidget);
    expect(find.byKey(const Key('home_title')), findsNothing);
    expect(selected(tester, 2), isTrue);
    expect(selected(tester, 0), isFalse);
    expect(router.currentUrl, '${AppPaths.home}/${AppPaths.exerciseTab}');
    semantics.dispose();
  });

  testWidgets('a tab opens from its own address', (tester) async {
    await pumpHome(tester, path: '${AppPaths.home}/${AppPaths.facesTab}');

    expect(find.byKey(const Key('faces_title')), findsOneWidget);
    expect(find.byKey(const Key('watch_faces_editor_button')), findsOneWidget);
  });

  testWidgets('settings keeps the working screens', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.byKey(const Key('home_tab_3')));
    await tester.pumpAndSettle();

    final developer = find.byKey(const Key('settings_group_developer'));
    await reveal(tester, developer);
    await tester.tap(developer);
    await tester.pumpAndSettle();
    expect(find.byKey(Key(DashboardLink.watchTest.identifier)), findsOneWidget);
  });

  testWidgets('the dock folds on scroll down and opens on scroll up', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpHome(tester);
    double height() =>
        tester.getSize(find.byKey(const Key('home_tab_0'))).height;
    final open = height();

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(height(), lessThan(open));

    await tester.drag(find.byType(ListView), const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(height(), open);
  });

  testWidgets('a toast floats above the dock', (tester) async {
    await pumpHome(tester);

    ModalService.showToast(
      context: tester.element(find.byKey(const Key('home_title'))),
      message: 'Sent',
      tone: StatusTone.success,
    );
    await tester.pumpAndSettle();

    final toast = tester.getRect(find.byKey(const Key('app_toast')));
    final dock = tester.getRect(find.byKey(const Key('home_tab_0')));
    expect(toast.bottom, lessThan(dock.top));
    expect(find.text('Sent'), findsOneWidget);
  });

  testWidgets('the dock fits a small phone with large text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final semantics = tester.ensureSemantics();

    await pumpHome(tester);

    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });
}
