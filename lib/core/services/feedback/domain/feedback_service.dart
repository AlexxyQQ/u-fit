import 'enums/feedback_cue.dart';

abstract interface class IFeedbackService {
  Future<void> play({required FeedbackCue cue, required bool sound});
}
