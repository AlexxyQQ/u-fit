import 'package:flutter/rendering.dart';

class ReportDayPlotPainter extends CustomPainter {
  const ReportDayPlotPainter({
    required this.shares,
    required this.values,
    required this.low,
    required this.high,
    required this.grid,
    required this.showDots,
    required this.gridColor,
    required this.markColor,
    required this.seriesColor,
    required this.bandColor,
    required this.ringColor,
    this.band,
    this.second,
  });

  static const double seriesDash = 5;
  static const double seriesGap = 4;
  static const double dotRadius = 3;
  static const double ringWidth = 1.5;

  final List<double> shares;
  final List<int> values;
  final double low;
  final double high;
  final List<double> grid;
  final bool showDots;
  final Color gridColor;
  final Color markColor;
  final Color seriesColor;
  final Color bandColor;
  final Color ringColor;
  final (int, int)? band;
  final List<int>? second;

  double share(num value) =>
      high == low ? 0 : ((value - low) / (high - low)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    double y(num value) => size.height * (1 - share(value));
    double x(int index) => shares[index].clamp(0.0, 1.0) * size.width;
    if (band case (final from, final to)) {
      canvas.drawRect(
        Rect.fromLTRB(0, y(to), size.width, y(from)),
        Paint()..color = bandColor,
      );
    }
    final hairline = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final value in grid) {
      final top = y(value) - 0.5;
      canvas.drawLine(Offset(0, top), Offset(size.width, top), hairline);
    }
    Path trace(List<int> series) {
      final path = Path();
      for (final (index, value) in series.indexed) {
        index == 0
            ? path.moveTo(x(index), y(value))
            : path.lineTo(x(index), y(value));
      }
      return path;
    }

    Paint pen(Color color) => Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    if (second case final second?) {
      for (final metric in trace(second).computeMetrics()) {
        for (var at = 0.0; at < metric.length; at += seriesDash + seriesGap) {
          canvas.drawPath(
            metric.extractPath(at, at + seriesDash),
            pen(seriesColor),
          );
        }
      }
    }
    canvas.drawPath(trace(values), pen(markColor));
    final last = values.length - 1;
    for (final (index, value) in values.indexed) {
      if (!showDots && index != last) {
        continue;
      }
      final centre = Offset(x(index), y(value));
      canvas
        ..drawCircle(centre, dotRadius + ringWidth, Paint()..color = ringColor)
        ..drawCircle(centre, dotRadius, Paint()..color = markColor);
    }
  }

  @override
  bool shouldRepaint(ReportDayPlotPainter oldDelegate) =>
      shares != oldDelegate.shares ||
      values != oldDelegate.values ||
      low != oldDelegate.low ||
      high != oldDelegate.high ||
      showDots != oldDelegate.showDots ||
      band != oldDelegate.band ||
      second != oldDelegate.second ||
      markColor != oldDelegate.markColor ||
      seriesColor != oldDelegate.seriesColor ||
      gridColor != oldDelegate.gridColor ||
      bandColor != oldDelegate.bandColor ||
      ringColor != oldDelegate.ringColor;
}
