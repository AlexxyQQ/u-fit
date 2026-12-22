import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class Viewfinder extends StatefulWidget {
  const Viewfinder({required this.flashes, required this.child, super.key});

  static const double minHeight = 380;
  static const double markSize = 26;
  static const double markInset = 14;
  static const double markWidth = 2;
  static const Duration flash = Duration(milliseconds: 380);

  final int flashes;
  final Widget child;

  @override
  State<Viewfinder> createState() => _ViewfinderState();
}

class _ViewfinderState extends State<Viewfinder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: Viewfinder.flash,
    value: 1,
  );

  @override
  void didUpdateWidget(Viewfinder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.flashes > oldWidget.flashes && !AppMotion.reduced(context)) {
      unawaited(_flash.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const side = BorderSide(
      color: TintColors.viewfinderMark,
      width: Viewfinder.markWidth,
    );
    const marks = [
      (Alignment.topLeft, Border(top: side, left: side)),
      (Alignment.topRight, Border(top: side, right: side)),
      (Alignment.bottomLeft, Border(bottom: side, left: side)),
      (Alignment.bottomRight, Border(bottom: side, right: side)),
    ];
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Viewfinder.minHeight),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: ColoredBox(
          color: TintColors.viewfinder,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: widget.child),
              for (final (alignment, border) in marks)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(Viewfinder.markInset),
                    child: Align(
                      alignment: alignment,
                      child: DecoratedBox(
                        decoration: BoxDecoration(border: border),
                        child: const SizedBox.square(
                          dimension: Viewfinder.markSize,
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                child: IgnorePointer(
                  child: FadeTransition(
                    opacity: ReverseAnimation(_flash),
                    child: const ColoredBox(color: TintColors.flash),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
