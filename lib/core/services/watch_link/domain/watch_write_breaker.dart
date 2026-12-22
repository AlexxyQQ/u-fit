abstract interface class IWatchWriteBreaker {
  static const Duration bootDelay = Duration(seconds: 10);
  static const Duration window = Duration(seconds: 30);
  static const int strikeLimit = 2;

  Stream<void> get changes;

  bool isHeld({required String kind});

  Future<bool> run({
    required String kind,
    required Future<void> Function() write,
  });

  Future<void> reset({required String kind});

  Future<void> settle();
}
