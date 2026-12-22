abstract interface class IWatchKeepAlive {
  Future<void> start();

  Future<void> stop();
}
