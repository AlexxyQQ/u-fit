import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:ultima_companion/core/error/typedef.dart';
import 'package:ultima_companion/features/watch_faces/domain/repositories/custom_face_drafts_repository.dart';
import 'package:ultima_companion/features/watch_faces/domain/repositories/watch_faces_repository.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/compile_custom_face_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/load_custom_face_drafts_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/pick_face_photo_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/save_custom_face_drafts_use_case.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/watch_faces_bloc.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/screens/legacy_custom_watch_face_screen.dart';

import '../../helpers/test_app.dart';

class _Drafts implements ICustomFaceDraftsRepository {
  String? saved;

  @override
  ResultFuture<String?> load() async => Right(saved);

  @override
  ResultFuture<void> save({required String json}) async {
    saved = json;
    return const Right(null);
  }
}

class _Faces extends Fake implements IWatchFacesRepository {}

class _Bloc extends MockBloc<WatchFacesEvent, WatchFacesState>
    implements WatchFacesBloc {}

void main() {
  setUpAll(loadTestTranslations);

  testWidgets('saves and reopens a named draft while disconnected', (
    tester,
  ) async {
    final locator = GetIt.asNewInstance();
    final drafts = _Drafts();
    final faces = _Faces();
    locator
      ..registerSingleton(LoadCustomFaceDraftsUseCase(repository: drafts))
      ..registerSingleton(SaveCustomFaceDraftsUseCase(repository: drafts))
      ..registerSingleton(PickFacePhotoUseCase(repository: faces))
      ..registerSingleton(CompileCustomFaceUseCase(repository: faces));
    addTearDown(locator.reset);
    final bloc = _Bloc();
    whenListen(
      bloc,
      const Stream<WatchFacesState>.empty(),
      initialState: const WatchFacesState(),
    );

    await tester.pumpWidget(
      RepositoryProvider<GetIt>.value(
        value: locator,
        child: BlocProvider<WatchFacesBloc>.value(
          value: bloc,
          child: MaterialApp(home: LegacyCustomWatchFaceScreen(onBack: () {})),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final name = find.byKey(const Key('custom_face_name'));
    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(name, 220, scrollable: list);
    await tester.enterText(name, 'Weekend');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    final save = find.byKey(const Key('custom_face_save_button'));
    await tester.scrollUntilVisible(save, 120, scrollable: list);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(drafts.saved, contains('"name":"Weekend"'));
    final apply = find.byKey(const Key('custom_face_apply_button'));
    expect(
      tester
          .widget<InkWell>(
            find.descendant(of: apply, matching: find.byType(InkWell)),
          )
          .onTap,
      isNull,
    );

    ScaffoldMessenger.of(tester.element(name)).removeCurrentSnackBar();
    await tester.enterText(name, 'Unsaved edit');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final draft = find.widgetWithText(ListTile, 'Weekend');
    await tester.scrollUntilVisible(draft, 180, scrollable: list);
    await tester.ensureVisible(draft);
    await tester.pumpAndSettle();
    await tester.tap(draft.hitTestable());
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(name, -120, scrollable: list);
    expect(tester.widget<TextField>(name).controller?.text, 'Weekend');
  });
}
