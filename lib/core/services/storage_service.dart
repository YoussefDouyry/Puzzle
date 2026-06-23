import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends ChangeNotifier {
  static const String _keyUnlockedLevel = 'currentUnlockedLevel';
  static const String _keyCoins = 'coins';
  static const String _keySound = 'soundEnabled';
  static const String _keyVibration = 'vibrationEnabled';
  static const String _keyTheme = 'selectedTheme';
  static const String _keyCompleted = 'completedLevels';
  static const String _keyBestMoves = 'bestMovesByLevel';
  static const String _keyLevelsCompletedSinceAd = 'levelsCompletedSinceAd';
  static const String _keyLastInterstitialTime = 'lastInterstitialTime';

  late SharedPreferences _prefs;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  int get currentUnlockedLevel => _prefs.getInt(_keyUnlockedLevel) ?? 1;

  int get coins => _prefs.getInt(_keyCoins) ?? 0;

  bool get soundEnabled => _prefs.getBool(_keySound) ?? true;

  bool get vibrationEnabled => _prefs.getBool(_keyVibration) ?? true;

  String get selectedTheme => _prefs.getString(_keyTheme) ?? 'default';

  int get levelsCompletedSinceAd =>
      _prefs.getInt(_keyLevelsCompletedSinceAd) ?? 0;

  int get lastInterstitialTime => _prefs.getInt(_keyLastInterstitialTime) ?? 0;

  Set<int> get completedLevels {
    final raw = _prefs.getString(_keyCompleted);
    if (raw == null) return {};
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => e as int).toSet();
  }

  Map<int, int> get bestMovesByLevel {
    final raw = _prefs.getString(_keyBestMoves);
    if (raw == null) return {};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(int.parse(k), v as int));
  }

  Future<void> setUnlockedLevel(int level) async {
    await _prefs.setInt(_keyUnlockedLevel, level);
    notifyListeners();
  }

  Future<void> setCoins(int value) async {
    await _prefs.setInt(_keyCoins, value);
    notifyListeners();
  }

  Future<void> addCoins(int amount) async {
    await setCoins(coins + amount);
  }

  Future<bool> spendCoins(int amount) async {
    if (coins < amount) return false;
    await setCoins(coins - amount);
    return true;
  }

  Future<void> setSoundEnabled(bool value) async {
    await _prefs.setBool(_keySound, value);
    notifyListeners();
  }

  Future<void> setVibrationEnabled(bool value) async {
    await _prefs.setBool(_keyVibration, value);
    notifyListeners();
  }

  Future<void> setSelectedTheme(String theme) async {
    await _prefs.setString(_keyTheme, theme);
  }

  Future<void> markLevelCompleted(int levelId, int moves) async {
    final completed = completedLevels..add(levelId);
    await _prefs.setString(
      _keyCompleted,
      jsonEncode(completed.toList()..sort()),
    );

    final best = bestMovesByLevel;
    final previous = best[levelId];
    if (previous == null || moves < previous) {
      best[levelId] = moves;
      await _prefs.setString(
        _keyBestMoves,
        jsonEncode(best.map((k, v) => MapEntry(k.toString(), v))),
      );
    }

    if (levelId >= currentUnlockedLevel) {
      await _prefs.setInt(_keyUnlockedLevel, levelId + 1);
    }
    notifyListeners();
  }

  Future<void> incrementLevelsCompletedSinceAd() async {
    await _prefs.setInt(_keyLevelsCompletedSinceAd, levelsCompletedSinceAd + 1);
  }

  Future<void> resetLevelsCompletedSinceAd() async {
    await _prefs.setInt(_keyLevelsCompletedSinceAd, 0);
  }

  Future<void> setLastInterstitialTime(int timestamp) async {
    await _prefs.setInt(_keyLastInterstitialTime, timestamp);
  }

  Future<void> resetProgress() async {
    await _prefs.remove(_keyUnlockedLevel);
    await _prefs.remove(_keyCoins);
    await _prefs.remove(_keyCompleted);
    await _prefs.remove(_keyBestMoves);
    await _prefs.remove(_keyLevelsCompletedSinceAd);
    await _prefs.remove(_keyLastInterstitialTime);
    notifyListeners();
  }
}
