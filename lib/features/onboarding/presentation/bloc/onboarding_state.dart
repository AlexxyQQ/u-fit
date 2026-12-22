part of 'onboarding_cubit.dart';

final class OnboardingState extends Equatable {
  const OnboardingState({
    required this.steps,
    this.index = 0,
    this.fromReview = false,
    this.profile = const [170, 65, 30, 0],
    this.profileChanged = false,
    this.stepGoal,
    this.goalChanged = false,
    this.face = WatchFaceStyle.rotary,
    this.faceProgress,
    this.faceFailed = false,
    this.isFinishing = false,
    this.outcome,
    this.failure,
  });

  final List<OnboardingStep> steps;
  final int index;
  final bool fromReview;

  final List<int> profile;
  final bool profileChanged;
  final int? stepGoal;
  final bool goalChanged;
  final WatchFaceStyle face;
  final double? faceProgress;
  final bool faceFailed;
  final bool isFinishing;
  final OnboardingOutcome? outcome;
  final Failure? failure;

  OnboardingStep get step => steps[index];

  bool get isFirst => index == 0;

  int get heightCm => profile[0];

  int get weightKg => profile[1];

  int get age => profile[2];

  int get sex => profile[3];

  bool get isAdult => age >= 18;

  String get bodySummary => LocaleKeys.features_onboarding_review_body.tr(
    namedArgs: {'height': '$heightCm', 'weight': '$weightKg'},
  );

  String? get errorMessage => failure?.displayText;

  OnboardingState copyWith({
    int? index,
    bool? fromReview,
    List<int>? profile,
    bool? profileChanged,
    int? stepGoal,
    bool? goalChanged,
    WatchFaceStyle? face,
    double? Function()? faceProgress,
    bool? faceFailed,
    bool? isFinishing,
    OnboardingOutcome? outcome,
    Failure? Function()? failure,
  }) => OnboardingState(
    steps: steps,
    index: index ?? this.index,
    fromReview: fromReview ?? this.fromReview,
    profile: profile ?? this.profile,
    profileChanged: profileChanged ?? this.profileChanged,
    stepGoal: stepGoal ?? this.stepGoal,
    goalChanged: goalChanged ?? this.goalChanged,
    face: face ?? this.face,
    faceProgress: faceProgress != null ? faceProgress() : this.faceProgress,
    faceFailed: faceFailed ?? this.faceFailed,
    isFinishing: isFinishing ?? this.isFinishing,
    outcome: outcome ?? this.outcome,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    steps,
    index,
    fromReview,
    profile,
    profileChanged,
    stepGoal,
    goalChanged,
    face,
    faceProgress,
    faceFailed,
    isFinishing,
    outcome,
    failure,
  ];
}
