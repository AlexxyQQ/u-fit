import 'package:flutter/material.dart';

class ReportTodayValue extends StatelessWidget {
  const ReportTodayValue({required this.text, this.size = 44, super.key});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: 'health_today_value',
    liveRegion: true,
    child: Text(
      text,
      key: const Key('health_today_value'),
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        fontSize: size,
        letterSpacing: 0,
        height: 1.1,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
}
