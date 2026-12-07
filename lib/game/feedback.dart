import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/app_state.dart';

/// Sound + haptics. Sounds are the game's own synthesised clips in
/// assets/sfx (made by tool/make_sfx.py). No permissions needed.
class TideFeedback {
  TideFeedback._();

  static AppState? _state;
  static final Map<String, AudioPlayer> _players = {};
  static AudioPlayer? _sea;
  static bool _audioOk = true;

  static bool get _haptics => _state?.hapticsOn ?? true;
  static bool get _sound => _state?.soundOn ?? true;

  static void bind(AppState state) {
    _state = state;
    state.addListener(_syncAmbience);
  }

  static Future<void> _play(String name, {double volume = 0.7}) async {
    if (!_sound || !_audioOk) return;
    try {
      final p = _players[name] ??= AudioPlayer()
        ..setReleaseMode(ReleaseMode.stop)
        ..setPlayerMode(PlayerMode.lowLatency);
      await p.stop();
      await p.play(AssetSource('sfx/$name.wav'), volume: volume);
    } catch (e) {
      // Audio unavailable (e.g. tests, unsupported platform) — stay silent.
      _audioOk = false;
      debugPrint('audio disabled: $e');
    }
  }

  /// Gentle sea ambience on the harbour map.
  static bool _wantSea = false;
  static Future<void> ambience(bool on) async {
    _wantSea = on;
    await _syncAmbienceAsync();
  }

  static void _syncAmbience() => _syncAmbienceAsync();

  static Future<void> _syncAmbienceAsync() async {
    if (!_audioOk) return;
    try {
      if (_wantSea && _sound) {
        if (_sea == null) {
          _sea = AudioPlayer()..setReleaseMode(ReleaseMode.loop);
          await _sea!.play(AssetSource('sfx/sea.wav'), volume: 0.25);
        } else if (_sea!.state != PlayerState.playing) {
          await _sea!.resume();
        }
      } else {
        await _sea?.pause();
      }
    } catch (e) {
      _audioOk = false;
      debugPrint('audio disabled: $e');
    }
  }

  /// A lamp tap.
  static void tap() {
    if (_haptics) HapticFeedback.selectionClick();
    _play('tap', volume: 0.5);
  }

  static void undo() {
    if (_haptics) HapticFeedback.selectionClick();
    _play('undo', volume: 0.45);
  }

  /// Any button press.
  static void press() {
    if (_haptics) HapticFeedback.lightImpact();
  }

  static void solved() {
    if (_haptics) HapticFeedback.mediumImpact();
    _play('solve');
  }

  static void star() => _play('star', volume: 0.6);

  static void unlock() {
    if (_haptics) HapticFeedback.mediumImpact();
    _play('unlock');
  }

  static void hint() => _play('hint', volume: 0.5);

  static void locked() {
    if (_haptics) HapticFeedback.heavyImpact();
    _play('locked', volume: 0.6);
  }

  /// Disable audio entirely (used by widget tests).
  @visibleForTesting
  static void disableAudio() => _audioOk = false;
}
