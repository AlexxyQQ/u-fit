import 'dart:async';

class WatchWriteEntry {
  Future<void> Function() write = () async {};
  Future<bool> Function()? confirm;
  Timer? timer;
  int version = 0;
  bool deferred = false;
  bool settled = false;
  bool failed = false;
}
