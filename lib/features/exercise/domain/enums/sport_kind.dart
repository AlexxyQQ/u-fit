enum SportKind {
  run(met: 9.8),
  walk(met: 3.5),
  swim(met: 7),
  free(met: 5);

  const SportKind({required this.met});

  final double met;

  bool get hasRoute => this == run || this == walk;

  bool get tracksHeart => this != swim;

  bool get countsLaps => this == swim;

  bool get hasSteps => hasRoute;
}
