import 'package:flutter/material.dart';

class SignalBars extends StatelessWidget {
  const SignalBars({required this.lit, required this.color, super.key});

  final int lit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final off = Theme.of(context).colorScheme.outlineVariant;
    return ExcludeSemantics(
      child: SizedBox(
        width: 15,
        height: 15,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 2,
          children: [
            for (var bar = 0; bar < 3; bar++)
              Expanded(
                child: SizedBox(
                  height: const [7.0, 12.0, 15.0][bar],
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: bar < lit ? color : off,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
