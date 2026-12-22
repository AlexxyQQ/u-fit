import 'dart:async';

import 'package:flutter/material.dart';

import '../design/enums/watch_face_style.dart';
import 'watch_dial_painter.dart';

class WatchDial extends StatefulWidget {
  const WatchDial({
    required this.face,
    required this.accent,
    this.dimmed = false,
    this.shift = Duration.zero,
    super.key,
  });

  final WatchFaceStyle face;
  final Color accent;
  final bool dimmed;
  final Duration shift;

  @override
  State<WatchDial> createState() => _WatchDialState();
}

class _WatchDialState extends State<WatchDial> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: widget.dimmed ? 0.28 : 1,
    child: CustomPaint(
      painter: WatchDialPainter(
        face: widget.face,
        time: DateTime.now().add(widget.shift),
        accent: widget.accent,
        style: Theme.of(context).textTheme.titleLarge!,
      ),
    ),
  );
}
