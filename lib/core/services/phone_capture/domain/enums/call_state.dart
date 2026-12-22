enum CallState {
  ringing,
  offHook,
  idle;

  static CallState? tryParse(String? value) {
    for (final state in values) {
      if (state.name == value) {
        return state;
      }
    }
    return null;
  }
}
