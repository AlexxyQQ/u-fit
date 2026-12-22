enum OnboardingStep {
  watch,
  permissions,
  forwarding,
  about,
  face,
  review;

  bool get needsPhoneEvents => this == permissions || this == forwarding;
}
