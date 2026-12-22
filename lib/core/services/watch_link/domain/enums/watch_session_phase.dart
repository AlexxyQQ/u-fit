enum WatchSessionPhase {
  disconnected,
  connecting,
  handshaking,
  awaitingConfirmation,
  ready,
  failed;

  bool get isReady => this == ready;

  bool get isBusy =>
      this == connecting || this == handshaking || this == awaitingConfirmation;
}
