enum WatchLinkStatus {
  disconnected,
  connecting,
  connected,
  disconnecting;

  bool get isConnected => this == connected;

  bool get isActive => this == connecting || this == connected;
}
