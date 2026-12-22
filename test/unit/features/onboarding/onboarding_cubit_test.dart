import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/platform_capabilities/domain/platform_capabilities.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_has_onboarded_use_case.dart';
import 'package:ultima_companion/features/onboarding/domain/enums/onboarding_step.dart';
import 'package:ultima_companion/features/onboarding/domain/usecases/get_onboarding_steps_use_case.dart';
import 'package:ultima_companion/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:ultima_companion/features/onboarding/presentation/enums/onboarding_outcome.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/custom_face_pixels.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/compile_custom_face_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/install_custom_face_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_step_goal_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/set_step_goal_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/set_watch_option_use_case.dart';

class _Capabilities extends Mock implements IPlatformCapabilities {}

class _ReadOption extends Mock implements ReadWatchOptionUseCase {}

class _SetOption extends Mock implements SetWatchOptionUseCase {}

class _ReadGoal extends Mock implements ReadStepGoalUseCase {}

class _SetGoal extends Mock implements SetStepGoalUseCase {}

class _SetOnboarded extends Mock implements SetHasOnboardedUseCase {}

class _CompileFace extends Mock implements CompileCustomFaceUseCase {}

class _InstallFace extends Mock implements InstallCustomFaceUseCase {}

void main() {
  late _Capabilities capabilities;
  late _SetOption setOption;
  late _ReadGoal readGoal;
  late _SetGoal setGoal;
  late _SetOnboarded setOnboarded;
  late _CompileFace compileFace;
  late _InstallFace installFace;

  final pixels = CustomFacePixels(
    background: Uint8List(0),
    digits: const [],
    digitWidth: 1,
    digitHeight: 1,
    positions: const <Point<int>>[],
    thumbnail: Uint8List(0),
  );

  const failure = Failure(messageKey: 'common.errors.somethingWentWrong');

  setUpAll(() {
    registerFallbackValue(WatchOption.profile);
    registerFallbackValue(pixels);
    registerFallbackValue(Uint8List(0));
  });

  setUp(() {
    capabilities = _Capabilities();
    setOption = _SetOption();
    readGoal = _ReadGoal();
    setGoal = _SetGoal();
    setOnboarded = _SetOnboarded();
    compileFace = _CompileFace();
    installFace = _InstallFace();
    when(
      () => compileFace(pixels: any(named: 'pixels')),
    ).thenAnswer((_) async => Right(Uint8List(1)));
    when(
      () => installFace(
        bytes: any(named: 'bytes'),
        faceId: any(named: 'faceId'),
      ),
    ).thenAnswer((_) => Stream.fromIterable(const [Right(0.5), Right(1)]));
    when(() => capabilities.canForwardPhoneEvents).thenReturn(true);
    when(
      () => setOption(
        option: any(named: 'option'),
        values: any(named: 'values'),
      ),
    ).thenAnswer((_) async => const Right([]));
    when(() => readGoal()).thenAnswer((_) async => const Right(8000));
    when(
      () => setGoal(steps: any(named: 'steps')),
    ).thenAnswer((_) async => const Right(9000));
    when(
      () => setOnboarded(value: true),
    ).thenAnswer((_) async => const Right(null));
  });

  OnboardingCubit build() => OnboardingCubit(
    getSteps: GetOnboardingStepsUseCase(capabilities: capabilities),
    readOption: _ReadOption(),
    setOption: setOption,
    readStepGoal: readGoal,
    setStepGoal: setGoal,
    setHasOnboarded: setOnboarded,
    compileFace: compileFace,
    installFace: installFace,
  );

  test('a phone that cannot forward events skips those steps', () {
    when(() => capabilities.canForwardPhoneEvents).thenReturn(false);

    expect(build().state.steps, [
      OnboardingStep.watch,
      OnboardingStep.about,
      OnboardingStep.face,
      OnboardingStep.review,
    ]);
  });

  test('a step opened from review returns to review', () {
    final cubit = build()..edit(step: OnboardingStep.about);
    expect(cubit.state.step, OnboardingStep.about);

    cubit.next();

    expect(cubit.state.step, OnboardingStep.review);
    expect(cubit.state.fromReview, isFalse);
  });

  test('finishing untouched writes nothing to the watch', () async {
    final cubit = build();
    await cubit.loadStepGoal();

    await cubit.finish(watchReady: true);

    expect(cubit.state.outcome, OnboardingOutcome.ready);
    verifyNever(
      () => setOption(
        option: any(named: 'option'),
        values: any(named: 'values'),
      ),
    );
    verifyNever(() => setGoal(steps: any(named: 'steps')));
  });

  test('finishing sends the changed profile and step goal', () async {
    final cubit = build();
    await cubit.loadStepGoal();
    cubit
      ..changeProfile(weightKg: 70)
      ..changeStepGoal(steps: 9000);

    await cubit.finish(watchReady: true);

    verify(
      () => setOption(option: WatchOption.profile, values: [170, 70, 30, 0]),
    ).called(1);
    verify(() => setGoal(steps: 9000)).called(1);
  });

  test('says so when the watch rejects a setting', () async {
    when(
      () => setOption(
        option: any(named: 'option'),
        values: any(named: 'values'),
      ),
    ).thenAnswer((_) async => const Left(failure));
    final cubit = build()..changeProfile(age: 40);

    await cubit.finish(watchReady: true);

    expect(cubit.state.outcome, OnboardingOutcome.watchRejected);
  });

  test('stays on setup when completion cannot be stored', () async {
    when(
      () => setOnboarded(value: true),
    ).thenAnswer((_) async => const Left(failure));
    final cubit = build();

    await cubit.finish(watchReady: false);

    expect(cubit.state.outcome, isNull);
    expect(cubit.state.isFinishing, isFalse);
    expect(cubit.state.failure, failure);
  });

  test('finishing with a ready watch sends the chosen face', () async {
    final cubit = build();
    final progress = <double>[];
    cubit.stream.listen((state) {
      final value = state.faceProgress;
      if (value != null) {
        progress.add(value);
      }
    });

    await cubit.finish(watchReady: true, renderFace: () async => pixels);

    expect(progress, [0, 0.5, 1]);
    expect(cubit.state.outcome, OnboardingOutcome.ready);
  });

  test(
    'a failed face upload keeps setup open until retried or skipped',
    () async {
      when(
        () => installFace(
          bytes: any(named: 'bytes'),
          faceId: any(named: 'faceId'),
        ),
      ).thenAnswer((_) => Stream.value(const Left(failure)));
      final cubit = build();

      await cubit.finish(watchReady: true, renderFace: () async => pixels);

      expect(cubit.state.faceFailed, isTrue);
      expect(cubit.state.isFinishing, isFalse);
      expect(cubit.state.outcome, isNull);
      verifyNever(() => setOnboarded(value: true));

      await cubit.finish(watchReady: true);

      expect(cubit.state.outcome, OnboardingOutcome.ready);
    },
  );

  test('a remembered watch that is away reports paired', () async {
    final cubit = build();

    await cubit.finish(watchReady: false, watchPaired: true);

    expect(cubit.state.outcome, OnboardingOutcome.paired);
  });

  test('no face is sent without a ready watch', () async {
    final cubit = build();

    await cubit.finish(watchReady: false, renderFace: () async => pixels);

    verifyNever(() => compileFace(pixels: any(named: 'pixels')));
    expect(cubit.state.outcome, OnboardingOutcome.saved);
  });
}
