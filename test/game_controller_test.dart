import 'package:color_sort_puzzle_kids/core/services/storage_service.dart';
import 'package:color_sort_puzzle_kids/features/game/logic/game_controller.dart';
import 'package:color_sort_puzzle_kids/features/game/logic/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
  });

  group('GameController', () {
    test('undoShouldRestorePreviousMove', () async {
      final controller = GameController(storage: storage, levelId: 1);
      await controller.loadLevel();

      var poured = false;
      for (var i = 0; i < controller.tubes.length; i++) {
        for (var j = 0; j < controller.tubes.length; j++) {
          if (i == j) continue;
          final count = controller.pour(i, j);
          if (count > 0) {
            poured = true;
            break;
          }
        }
        if (poured) break;
      }

      expect(poured, isTrue);
      final movesAfterPour = controller.moveCount;

      final undone = await controller.undo(free: true);
      expect(undone, isTrue);
      expect(controller.moveCount, movesAfterPour - 1);
    });

    test('restartShouldResetMoveCount', () async {
      final controller = GameController(storage: storage, levelId: 1);
      await controller.loadLevel();

      for (var i = 0; i < controller.tubes.length; i++) {
        for (var j = 0; j < controller.tubes.length; j++) {
          if (i != j && controller.pour(i, j) > 0) break;
        }
        if (controller.moveCount > 0) break;
      }
      expect(controller.moveCount, greaterThan(0));

      controller.restart();
      expect(controller.moveCount, 0);
      expect(controller.isWon, isFalse);
    });

    test('levelUnlockShouldAdvanceAfterCompletion', () async {
      await storage.markLevelCompleted(1, 5);
      expect(storage.currentUnlockedLevel, 2);
      expect(storage.completedLevels.contains(1), isTrue);
    });

    test('coinsRewardShouldIncreaseAfterLevelComplete', () async {
      final initialCoins = storage.coins;
      await storage.addCoins(GameController.baseCoinReward);
      expect(storage.coins, initialCoins + GameController.baseCoinReward);
    });

    test('pourShouldDetectVictory', () async {
      final controller = GameController(storage: storage, levelId: 1);
      await controller.loadLevel();
      controller.restart();

      final sortedTubes = [
        ['red', 'red', 'red', 'red'],
        ['blue', 'blue', 'blue', 'blue'],
        <String>[],
        <String>[],
      ];

      for (var t = 0; t < controller.tubes.length; t++) {
        controller.tubes[t].pourOut(controller.tubes[t].colors.length);
        controller.tubes[t].pourIn(List<String>.from(sortedTubes[t]));
      }

      expect(GameRules.isLevelCompleted(controller.tubes), isTrue);
    });
  });
}
