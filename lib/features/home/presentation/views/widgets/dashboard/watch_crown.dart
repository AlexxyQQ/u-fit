import 'dart:math';

import 'package:flutter/material.dart';

class WatchCrown extends StatefulWidget {
  const WatchCrown({
    required this.label,
    required this.value,
    required this.increasedValue,
    required this.decreasedValue,
    required this.onStep,
    super.key,
  });

  /// Visible crown, as in the prototype's `.knurled-side-crown` (13 x 48).
  static const double width = 13;
  static const double height = 48;

  /// Extra grab area each side (`.knurled-side-crown::after { inset: 0 -16px }`).
  static const double reach = 16;

  /// Pointer travel, in logical pixels, that turns the crown by one step.
  static const double travel = 8;

  /// CSS `linear-gradient(<degrees>, ...)` on a square, as a Flutter gradient.
  static LinearGradient titanium({
    required Brightness brightness,
    required double degrees,
  }) {
    final dark = brightness == Brightness.dark;
    final radians = degrees * pi / 180;
    final reach = sin(radians).abs() + cos(radians).abs();
    final heading = Alignment(sin(radians) * reach, -cos(radians) * reach);
    return LinearGradient(
      begin: -heading,
      end: heading,
      colors: dark
          ? const [Color(0xFF52535C), Color(0xFF9E9FA9), Color(0xFF3A3B42)]
          : const [
              Color(0xFFD4D6DC),
              Color(0xFF8E919B),
              Color(0xFFE6E8EE),
              Color(0xFF777A84),
            ],
      stops: dark ? const [0, 0.5, 1] : const [0, 0.48, 0.78, 1],
    );
  }

  final String label;
  final String value;
  final String increasedValue;
  final String decreasedValue;

  /// Called with +1 (drag down / increase) or -1 (drag up / decrease).
  final ValueChanged<int> onStep;

  @override
  State<WatchCrown> createState() => _WatchCrownState();
}

class _WatchCrownState extends State<WatchCrown> {
  double _travelled = 0;

  void _drag(double dy) {
    _travelled += dy;
    if (_travelled.abs() < WatchCrown.travel) {
      return;
    }
    widget.onStep(_travelled > 0 ? 1 : -1);
    _travelled = 0;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Semantics(
      identifier: 'dashboard_crown',
      slider: true,
      label: widget.label,
      value: widget.value,
      increasedValue: widget.increasedValue,
      decreasedValue: widget.decreasedValue,
      onIncrease: () => widget.onStep(1),
      onDecrease: () => widget.onStep(-1),
      child: GestureDetector(
        key: const Key('dashboard_crown'),
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: (_) => _travelled = 0,
        onVerticalDragUpdate: (details) => _drag(details.delta.dy),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: WatchCrown.reach),
          child: SizedBox(
            width: WatchCrown.width,
            height: WatchCrown.height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: WatchCrown.titanium(
                  brightness: brightness,
                  degrees: brightness == Brightness.dark ? 135 : 145,
                ),
                border: Border.all(color: const Color(0x40FFFFFF)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x80000000),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var line = 0; line < 4; line++)
                      const SizedBox(
                        height: 1.5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color(0x73000000),
                            borderRadius: BorderRadius.all(Radius.circular(1)),
                          ),
                          child: SizedBox(width: double.infinity),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
