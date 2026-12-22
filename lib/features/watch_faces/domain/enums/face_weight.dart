enum FaceWeight {
  regular(value: 400),
  medium(value: 600),
  bold(value: 700);

  const FaceWeight({required this.value});

  final int value;
}
