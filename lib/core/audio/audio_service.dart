import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Generic audio events. The engine/UI only emits events; mapping to files is
/// configuration (see assets/audio/README.md for sources & CC0 licence).
enum SfxEvent {
  click,
  correct,
  wrong,
  levelComplete,
  achievement,
  playerLevelUp,
}

abstract interface class AudioService {
  /// Must never throw: audio failure must not interrupt gameplay.
  Future<void> play(SfxEvent event);
  set sfxEnabled(bool value);
  bool get sfxEnabled;
}

class SilentAudioService implements AudioService {
  @override
  bool sfxEnabled = false;

  final List<SfxEvent> played = [];

  @override
  Future<void> play(SfxEvent event) async {
    if (sfxEnabled) played.add(event);
  }
}

class AudioPlayersAudioService implements AudioService {
  AudioPlayersAudioService({required bool sfxEnabled})
    : _sfxEnabled = sfxEnabled;

  static const Map<SfxEvent, String> assetFor = {
    SfxEvent.click: 'audio/click.mp3',
    SfxEvent.correct: 'audio/correct.mp3',
    SfxEvent.wrong: 'audio/wrong.mp3',
    SfxEvent.levelComplete: 'audio/level_complete.mp3',
    SfxEvent.achievement: 'audio/achievement.mp3',
    SfxEvent.playerLevelUp: 'audio/player_level_up.mp3',
  };

  bool _sfxEnabled;
  final AudioPlayer _player = AudioPlayer();

  @override
  bool get sfxEnabled => _sfxEnabled;

  @override
  set sfxEnabled(bool value) {
    _sfxEnabled = value;
    if (!value) {
      _player.stop().catchError((Object _) {});
    }
  }

  @override
  Future<void> play(SfxEvent event) async {
    if (!_sfxEnabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource(assetFor[event]!));
    } catch (e) {
      debugPrint('Audio playback failed for $event: $e');
    }
  }
}
