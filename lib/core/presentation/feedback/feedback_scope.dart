import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../services/feedback/domain/enums/feedback_cue.dart';
import '../../services/feedback/domain/feedback_service.dart';

class FeedbackScope extends InheritedWidget {
  const FeedbackScope({
    required this.service,
    required this.sound,
    required super.child,
    super.key,
  });

  final IFeedbackService service;
  final bool sound;

  static void cue(
    BuildContext context, {
    required FeedbackCue cue,
    bool? sound,
  }) {
    final scope = context.getInheritedWidgetOfExactType<FeedbackScope>();
    if (scope != null) {
      unawaited(scope.service.play(cue: cue, sound: sound ?? scope.sound));
    }
  }

  @override
  bool updateShouldNotify(FeedbackScope oldWidget) =>
      service != oldWidget.service || sound != oldWidget.sound;
}
