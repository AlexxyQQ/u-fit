import 'package:flutter/material.dart';

class ReportTrack extends StatelessWidget {
  const ReportTrack({required this.share, required this.child, super.key});

  factory ReportTrack.filled({
    required double share,
    required Color color,
    Key? key,
  }) => ReportTrack(
    key: key,
    share: share,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
    ),
  );

  final double share;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: SizedBox(
          height: 10,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: share.clamp(0, 1),
            heightFactor: 1,
            child: child,
          ),
        ),
      ),
    ),
  );
}
