import 'package:flutter/material.dart';

class ReportPairBars extends StatelessWidget {
  const ReportPairBars({
    required this.systolic,
    required this.diastolic,
    required this.color,
    super.key,
  });

  static const int ceiling = 180;

  final int systolic;
  final int? diastolic;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final diastolic = this.diastolic;
    return ExcludeSemantics(
      child: Column(
        spacing: 3,
        children: [
          for (final (reading, fill) in [
            (systolic, color),
            if (diastolic != null) (diastolic, color.withValues(alpha: 0.45)),
          ])
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: (reading / ceiling).clamp(0, 1),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: const SizedBox(height: 5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
