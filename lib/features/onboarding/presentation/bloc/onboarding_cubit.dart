import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/presentation/design/enums/watch_face_style.dart';
import '../../../../core/presentation/failure_text.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../app_settings/domain/usecases/set_has_onboarded_use_case.dart';
import '../../../watch_faces/domain/entities/custom_face_pixels.dart';
import '../../../watch_faces/domain/usecases/compile_custom_face_use_case.dart';
import '../../../watch_faces/domain/usecases/install_custom_face_use_case.dart';
import '../../../watch_settings/domain/usecases/read_step_goal_use_case.dart';
import '../../../watch_settings/domain/usecases/read_watch_option_use_case.dart';
import '../../../watch_settings/domain/usecases/set_step_goal_use_case.dart';
import '../../../watch_settings/domain/usecases/set_watch_option_use_case.dart';
import '../../domain/enums/onboarding_step.dart';
import '../../domain/usecases/get_onboarding_steps_use_case.dart';
import '../enums/onboarding_outcome.dart';

part 'onboarding_state.dart';

@injectable
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit({
    required GetOnboardingStepsUseCase getSteps,
    required ReadWatchOptionUseCase readOption,
    required SetWatchOptionUseCase setOption,
    required ReadStepGoalUseCase readStepGoal,
    required SetStepGoalUseCase setStepGoal,
    required SetHasOnboardedUseCase setHasOnboarded,
    required CompileCustomFaceUseCase compileFace,
    required InstallCustomFaceUseCase installFace,
  }) : _readOption = readOption,
       _setOption = setOption,
       _readStepGoal = readStepGoal,
       _setStepGoal = setStepGoal,
       _setHasOnboarded = setHasOnboarded,
       _compileFace = compileFace,
       _installFace = installFace,
       super(OnboardingState(steps: getSteps()));

  final ReadWatchOptionUseCase _readOption;
  final SetWatchOptionUseCase _setOption;
  final ReadStepGoalUseCase _readStepGoal;
  final SetStepGoalUseCase _setStepGoal;
  final SetHasOnboardedUseCase _setHasOnboarded;
  final CompileCustomFaceUseCase _compileFace;
  final InstallCustomFaceUseCase _installFace;

  Future<void> loadProfile() async {
    final result = await _readOption(option: WatchOption.profile);
    if (isClosed || state.profileChanged) {
      return;
    }
    emit(
      result.fold(
        (failure) => state.copyWith(failure: () => failure),
        (profile) => state.copyWith(profile: profile),
      ),
    );
  }

  Future<void> loadStepGoal() async {
    if (state.stepGoal != null) {
      return;
    }
    final result = await _readStepGoal();
    if (isClosed || state.stepGoal != null) {
      return;
    }
    emit(
      result.fold(
        (failure) => state.copyWith(failure: () => failure),
        (goal) => state.copyWith(stepGoal: goal),
      ),
    );
  }

  void next() => _goTo(
    index: state.fromReview
        ? state.steps.length - 1
        : min(state.index + 1, state.steps.length - 1),
  );

  void back() => _goTo(
    index: state.fromReview ? state.steps.length - 1 : max(state.index - 1, 0),
  );

  void edit({required OnboardingStep step}) =>
      _goTo(index: state.steps.indexOf(step), fromReview: true);

  void _goTo({required int index, bool fromReview = false}) {
    if (!state.isFinishing) {
      emit(state.copyWith(index: index, fromReview: fromReview));
    }
  }

  void chooseFace({required WatchFaceStyle face}) =>
      emit(state.copyWith(face: face, faceFailed: false));

  void changeProfile({int? heightCm, int? weightKg, int? age, int? sex}) =>
      emit(
        state.copyWith(
          profile: [
            heightCm ?? state.heightCm,
            weightKg ?? state.weightKg,
            age ?? state.age,
            sex ?? state.sex,
          ],
          profileChanged: true,
        ),
      );

  void changeStepGoal({required int steps}) =>
      emit(state.copyWith(stepGoal: steps, goalChanged: true));

  Future<void> finish({
    required bool watchReady,
    bool watchPaired = false,
    Future<CustomFacePixels> Function()? renderFace,
  }) async {
    if (state.isFinishing || state.outcome != null) {
      return;
    }
    emit(
      state.copyWith(isFinishing: true, faceFailed: false, failure: () => null),
    );
    if (watchReady && renderFace != null) {
      emit(state.copyWith(faceProgress: () => 0));
      final failure = await _sendFace(pixels: await renderFace());
      if (isClosed) {
        return;
      }
      if (failure != null) {
        emit(
          state.copyWith(
            isFinishing: false,
            faceFailed: true,
            faceProgress: () => null,
            failure: () => failure,
          ),
        );
        return;
      }
      emit(state.copyWith(faceProgress: () => null));
    }
    var rejected = false;
    if (state.profileChanged) {
      final result = await _setOption(
        option: WatchOption.profile,
        values: state.profile,
      );
      rejected = result.isLeft();
    }
    final goal = state.stepGoal;
    if (watchReady && state.goalChanged && goal != null) {
      final result = await _setStepGoal(steps: goal);
      rejected = rejected || result.isLeft();
    }
    final stored = await _setHasOnboarded(value: true);
    if (isClosed) {
      return;
    }
    emit(
      stored.fold(
        (failure) => state.copyWith(isFinishing: false, failure: () => failure),
        (_) => state.copyWith(
          outcome: !watchReady
              ? watchPaired
                    ? OnboardingOutcome.paired
                    : OnboardingOutcome.saved
              : rejected
              ? OnboardingOutcome.watchRejected
              : OnboardingOutcome.ready,
        ),
      ),
    );
  }

  Future<Failure?> _sendFace({required CustomFacePixels pixels}) async {
    final compiled = await _compileFace(pixels: pixels);
    return compiled.fold((failure) async => failure, (bytes) async {
      final uploads = _installFace(
        bytes: bytes,
        faceId: Random.secure().nextInt(0x7ffffffe) + 1,
      );
      await for (final upload in uploads) {
        if (isClosed) {
          return null;
        }
        final failure = upload.fold((failure) => failure, (progress) {
          emit(state.copyWith(faceProgress: () => progress));
          return null;
        });
        if (failure != null) {
          return failure;
        }
      }
      return null;
    });
  }
}
