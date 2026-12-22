import '../enums/bmi_band.dart';

class BmiReading {
  const BmiReading({required this.heightCm, required this.weightKg});

  final int heightCm;
  final int weightKg;

  double get squareMetres => heightCm * heightCm / 10000;

  double get value => weightKg / squareMetres;

  BmiBand get band => BmiBand.of(bmi: value);

  int get healthyLowKg => (18.5 * squareMetres).ceil();

  int get healthyHighKg => (24.9 * squareMetres).floor();

  double get fivePercentKg => weightKg * 0.05;
}
