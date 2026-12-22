import 'package:flutter/rendering.dart';

import '../../../enums/report_style.dart';

class ReportPlotPainter extends CustomPainter {
  const ReportPlotPainter({
    required this.style,
    required this.values,
    required this.low,
    required this.high,
    required this.grid,
    required this.gridColor,
    required this.markColor,
    required this.fadedColor,
    required this.goalColor,
    required this.bandColor,
    required this.ringColor,
    required this.progress,
    this.goal,
    this.band,
    this.second,
  });

  static const double barGap = 8;
  static const double dash = 6;
  static const double dashGap = 4;
  static const double seriesDash = 5;
  static const double seriesGap = 4;
  static const double dotRadius = 4;
  static const double ringWidth = 2;

  final ReportStyle style;
  final List<int?> values;
  final double low;
  final double high;
  final List<double> grid;
  final Color gridColor;
  final Color markColor;
  final Color fadedColor;
  final Color goalColor;
  final Color bandColor;
  final Color ringColor;
  final double progress;
  final int? goal;
  final (int, int)? band;
  final List<int?>? second;

  double share(num value) =>
      high == low ? 0 : ((value - low) / (high - low)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    double y(num value) => size.height * (1 - share(value));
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
    final count = values.length;
    if (style == ReportStyle.bars) {
      final width = (size.width - barGap * (count - 1)) / count;
      for (final (index, value) in values.indexed) {
        if (value == null) {
          continue;
        }
        final left = index * (width + barGap);
        final height = size.height * share(value) * progress;
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(left, size.height - height, width, height),
            topLeft: const Radius.circular(5),
            topRight: const Radius.circular(5),
            bottomLeft: const Radius.circular(2),
            bottomRight: const Radius.circular(2),
          ),
          Paint()..color = index == count - 1 ? markColor : fadedColor,
        );
      }
    } else {
      double x(int index) => (index + 0.5) / count * size.width;
      Path trace(List<int?> series) {
        final path = Path();
        var drawing = false;
        for (final (index, value) in series.indexed) {
          if (value == null) {
            drawing = false;
            continue;
          }
          drawing
              ? path.lineTo(x(index), y(value))
              : path.moveTo(x(index), y(value));
          drawing = true;
        }
        return path;
      }

      Paint pen(Color color) => Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      if (second case final second?) {
        for (final metric in trace(second).computeMetrics()) {
          for (var at = 0.0; at < metric.length; at += seriesDash + seriesGap) {
            canvas.drawPath(
              metric.extractPath(at, at + seriesDash),
              pen(goalColor),
            );
          }
        }
      }
      canvas.drawPath(trace(values), pen(markColor));
      for (final (index, value) in values.indexed) {
        if (value == null) {
          continue;
        }
        final centre = Offset(x(index), y(value));
        canvas
          ..drawCircle(
            centre,
            dotRadius + ringWidth,
            Paint()..color = ringColor,
          )
          ..drawCircle(centre, dotRadius, Paint()..color = markColor);
      }
    }
    if (goal case final goal?) {
      final top = y(goal) - 1;
      final pen = Paint()
        ..color = goalColor
        ..strokeWidth = 2;
      for (var left = 0.0; left < size.width; left += dash + dashGap) {
        final right = (left + dash).clamp(0.0, size.width);
        canvas.drawLine(Offset(left, top), Offset(right, top), pen);
      }
    }
  }

  @override
  bool shouldRepaint(ReportPlotPainter oldDelegate) =>
      style != oldDelegate.style ||
      values != oldDelegate.values ||
      low != oldDelegate.low ||
      high != oldDelegate.high ||
      goal != oldDelegate.goal ||
      band != oldDelegate.band ||
      second != oldDelegate.second ||
      progress != oldDelegate.progress ||
      markColor != oldDelegate.markColor ||
      fadedColor != oldDelegate.fadedColor ||
      gridColor != oldDelegate.gridColor ||
      goalColor != oldDelegate.goalColor ||
      bandColor != oldDelegate.bandColor ||
      ringColor != oldDelegate.ringColor;
}
