/// The records the watch keeps with a timestamp. [code] is the history query.
enum SpotKind {
  heart(0),
  pressure(1),
  oxygen(2);

  const SpotKind(this.code);

  final int code;
}
