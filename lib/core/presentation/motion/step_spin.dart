import 'package:flutter/widgets.dart';

import '../design/app_motion.dart';

class StepSpin extends StatefulWidget {
  const StepSpin({required this.child, super.key});

  final Widget child;

  @override
  State<StepSpin> createState() => _StepSpinState();
}

class _StepSpinState extends State<StepSpin>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.spin,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.reset();
    } else if (!_controller.isAnimating) {
      _controller.repeat().ignore();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _controller.drive(CurveTween(curve: AppMotion.spinStep)),
    child: widget.child,
  );
}
