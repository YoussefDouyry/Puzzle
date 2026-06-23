import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import 'storage_service.dart';

class SoundService {
  SoundService(this._storage);

  final StorageService _storage;
  final AudioPlayer _player = AudioPlayer();

  Future<void> playTap() => _play('tap.wav');
  Future<void> playPour() => _play('pour.wav');
  Future<void> playSuccess() => _play('success.wav');
  Future<void> playError() => _play('error.wav');
  Future<void> playVictory() => _play('victory.wav');

  Future<void> _play(String file) async {
    if (!_storage.soundEnabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/$file'));
    } catch (_) {
      // Asset may be missing during development; fail silently.
    }
  }

  Future<void> vibrateLight() async {
    if (!_storage.vibrationEnabled) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  void dispose() {
    _player.dispose();
  }
}
