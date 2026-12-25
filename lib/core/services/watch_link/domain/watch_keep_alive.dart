abstract interface class IWatchKeepAlive {
  Future<void> start();

  Future<void> stop();

  Future<bool> isUnrestricted();

  Future<void> requestUnrestricted();
}
