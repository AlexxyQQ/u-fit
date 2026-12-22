import 'package:flutter/material.dart';

import '../design/app_spacing.dart';
import '../design/enums/status_tone.dart';
import 'status_mark.dart';

class ToastBody extends StatelessWidget {
  const ToastBody({required this.tone, required this.message, super.key});

  final StatusTone tone;
  final String message;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.sm,
    children: [
      StatusMark(tone: tone),
      Flexible(child: Text(message)),
    ],
  );
}
