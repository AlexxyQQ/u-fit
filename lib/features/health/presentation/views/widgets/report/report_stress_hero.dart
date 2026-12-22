import 'package:flutter/material.dart';

import '../../../enums/stress_level.dart';
import 'report_gauge.dart';
import 'report_stress_levels.dart';

class ReportStressHero extends StatelessWidget {
  const ReportStressHero({required this.score, super.key});

  final int score;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      ReportGauge(score: score),
      ReportStressLevels(current: StressLevel.of(score: score)),
    ],
  );
}
