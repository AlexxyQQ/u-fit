import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../../../config/constants/gen/assets.gen.dart';
import '../../logger/data/app_logger.dart';
import '../domain/enums/feedback_cue.dart';
import '../domain/feedback_service.dart';

@LazySingleton(as: IFeedbackService)
class FeedbackServiceImpl implements IFeedbackService {
  FeedbackServiceImpl();

  final Map<FeedbackCue, AudioPlayer> _players = {};

  static AudioContext audioContext() => AudioContext(
    android: AudioContextConfig(
      focus: AudioContextConfigFocus.mixWithOthers,
      respectSilence: true,
    ).buildAndroid(),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient, options: {}),
  );

  @override
  Future<void> play({required FeedbackCue cue, required bool sound}) async {
    await switch (cue) {
      FeedbackCue.thock => HapticFeedback.lightImpact(),
      FeedbackCue.detent => HapticFeedback.selectionClick(),
      FeedbackCue.click => Future<void>.value(),
      FeedbackCue.chime => HapticFeedback.mediumImpact(),
    };
    if (!sound) {
      return;
    }
    try {
      final player = _players[cue] ??= await _load(cue: cue);
      await player.stop();
      await player.resume();
    } on Exception catch (error, stackTrace) {
      AppLogger.warning(
        'Could not play the ${cue.name} sound',
        error: error,
        stackTrace: stackTrace,
        name: 'Feedback',
      );
    }
  }

  Future<AudioPlayer> _load({required FeedbackCue cue}) async {
    final player = AudioPlayer()..audioCache = AudioCache(prefix: '');
    await player.setAudioContext(audioContext());
    await player.setPlayerMode(PlayerMode.lowLatency);
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setSource(
      AssetSource(switch (cue) {
        FeedbackCue.thock => Assets.sounds.thock,
        FeedbackCue.detent => Assets.sounds.detent,
        FeedbackCue.click => Assets.sounds.click,
        FeedbackCue.chime => Assets.sounds.chime,
      }),
    );
    return player;
  }
}
