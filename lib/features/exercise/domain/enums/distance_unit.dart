enum DistanceUnit {
  kilometres(1000),
  miles(1609.344);

  const DistanceUnit(this.meters);

  final double meters;

  static DistanceUnit fromWatch({required int code}) =>
      code == 1 ? miles : kilometres;
}
