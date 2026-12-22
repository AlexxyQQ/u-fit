import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class HeroPedestal extends StatefulWidget {
  const HeroPedestal({super.key});

  @override
  State<HeroPedestal> createState() => _HeroPedestalState();
}

class _HeroPedestalState extends State<HeroPedestal>
    with SingleTickerProviderStateMixin {
  static final Animatable<double> _swell = Tween<double>(
    begin: 0.92,
    end: 1.06,
  ).chain(CurveTween(curve: Curves.easeInOut));
  static final Animatable<double> _glow = Tween<double>(
    begin: 0.7,
    end: 1,
  ).chain(CurveTween(curve: Curves.easeInOut));

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.breathe * 0.5,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.value = 1;
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true).ignore();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: FadeTransition(
        opacity: _controller.drive(_glow),
        child: ScaleTransition(
          scale: _controller.drive(_swell),
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: ClipOval(
              child: SizedBox(
                width: 176,
                height: 26,
                // CSS `ellipse at center` (farthest-corner): a circular
                // gradient on a square, stretched to the 176 x 26 box.
                child: FittedBox(
                  fit: BoxFit.fill,
                  child: SizedBox.square(
                    dimension: 176,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          radius: sqrt1_2,
                          colors: [
                            Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.26),
                            WatchColors.second.withValues(alpha: 0.1),
                            WatchColors.second.withValues(alpha: 0),
                          ],
                          stops: const [0, 0.48, 0.74],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
