enum ProgressFillStatus {
  idle,
  busy,
  done,
  failed;

  bool get isBusy => this == busy;

  String get labelKey => switch (this) {
    idle => '',
    busy => 'common.words.applying',
    done => 'common.words.applied',
    failed => 'common.words.retry',
  };
}
