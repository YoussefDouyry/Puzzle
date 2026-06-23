import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../core/services/storage_service.dart';
import '../models/level_model.dart';
import '../models/move_model.dart';
import '../models/tube_model.dart';
import 'game_rules.dart';

class GameController extends ChangeNotifier {
  GameController({
    required StorageService storage,
    required this.levelId,
  }) : _storage = storage;

  final StorageService _storage;
  final int levelId;

  static const int hintCost = 30;
  static const int undoCost = 20;
  static const int baseCoinReward = 10;
  static const int bonusCoinReward = 20;
  static const int bonusMoveThreshold = 15;

  LevelModel? _level;
  List<TubeModel> _tubes = [];
  final List<MoveModel> _history = [];
  int? _selectedIndex;
  int _moveCount = 0;
  bool _isWon = false;
  int _coinsEarned = 0;
  String? _hintMessage;

  LevelModel? get level => _level;
  List<TubeModel> get tubes => List.unmodifiable(_tubes);
  int? get selectedIndex => _selectedIndex;
  int get moveCount => _moveCount;
  bool get isWon => _isWon;
  int get coinsEarned => _coinsEarned;
  String? get hintMessage => _hintMessage;
  bool get canUndo => _history.isNotEmpty && !_isWon;

  Future<void> loadLevel() async {
    final levels = await _loadAllLevels();
    _level = levels.firstWhere(
      (l) => l.id == levelId,
      orElse: () => levels.first,
    );
    _resetFromLevel();
    notifyListeners();
  }

  Future<List<LevelModel>> _loadAllLevels() async {
    final raw = await rootBundle.loadString('assets/levels/levels.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => LevelModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  void _resetFromLevel() {
    final level = _level!;
    _tubes = level.tubes
        .map((colors) => TubeModel(colors: colors, capacity: level.capacity))
        .toList();
    _history.clear();
    _selectedIndex = null;
    _moveCount = 0;
    _isWon = false;
    _coinsEarned = 0;
    _hintMessage = null;
  }

  void restart() {
    _resetFromLevel();
    notifyListeners();
  }

  void selectTube(int index) {
    if (_isWon) return;

    if (_selectedIndex == null) {
      if (_tubes[index].isEmpty) return;
      _selectedIndex = index;
      notifyListeners();
      return;
    }

    if (_selectedIndex == index) {
      _selectedIndex = null;
      notifyListeners();
      return;
    }

    final poured = pour(_selectedIndex!, index);
    _selectedIndex = null;
    if (poured > 0) {
      notifyListeners();
    } else {
      if (!_tubes[index].isEmpty) {
        _selectedIndex = index;
      }
      notifyListeners();
    }
  }

  int pour(int sourceIndex, int targetIndex) {
    if (_isWon) return 0;

    final source = _tubes[sourceIndex];
    final target = _tubes[targetIndex];
    final count = GameRules.getPourableCount(source, target);
    if (count <= 0) return 0;

    final poured = List<String>.from(source.pourOut(count));
    target.pourIn(poured);
    _moveCount++;
    _history.add(
      MoveModel(
        sourceIndex: sourceIndex,
        targetIndex: targetIndex,
        pouredColors: poured,
        moveCount: _moveCount,
      ),
    );

    if (GameRules.isLevelCompleted(_tubes)) {
      _isWon = true;
      _calculateCoins();
      _saveProgress();
    }

    return poured.length;
  }

  void _calculateCoins() {
    _coinsEarned = baseCoinReward;
    if (_moveCount <= bonusMoveThreshold) {
      _coinsEarned += bonusCoinReward;
    }
  }

  Future<void> _saveProgress() async {
    await _storage.addCoins(_coinsEarned);
    await _storage.markLevelCompleted(levelId, _moveCount);
    await _storage.incrementLevelsCompletedSinceAd();
  }

  Future<bool> undo({bool free = false}) async {
    if (_history.isEmpty || _isWon) return false;

    if (!free) {
      final spent = await _storage.spendCoins(undoCost);
      if (!spent) return false;
    }

    final last = _history.removeLast();
    final source = _tubes[last.sourceIndex];
    final target = _tubes[last.targetIndex];
    final restored = target.pourOut(last.pouredColors.length);
    source.pourIn(restored);
    _moveCount = _history.isEmpty ? 0 : _history.last.moveCount;
    notifyListeners();
    return true;
  }

  Future<bool> useHint({bool free = false}) async {
    if (_isWon) return false;

    if (!free) {
      final spent = await _storage.spendCoins(hintCost);
      if (!spent) return false;
    }

    for (var i = 0; i < _tubes.length; i++) {
      for (var j = 0; j < _tubes.length; j++) {
        if (i == j) continue;
        final source = _tubes[i].copy();
        final target = _tubes[j].copy();
        if (GameRules.canPour(source, target)) {
          _hintMessage = 'Try pouring from tube ${i + 1} to tube ${j + 1}';
          notifyListeners();
          return true;
        }
      }
    }

    _hintMessage = 'No obvious move found — keep sorting!';
    notifyListeners();
    return true;
  }

  void clearHint() {
    _hintMessage = null;
    notifyListeners();
  }

  int get optimalMoveEstimate {
    final colorBlocks = _tubes.fold<int>(
      0,
      (sum, t) => sum + t.colors.length,
    );
    return (colorBlocks / 2).ceil().clamp(5, 50);
  }
}
