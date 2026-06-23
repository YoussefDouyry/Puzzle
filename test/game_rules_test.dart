import 'package:color_sort_puzzle_kids/features/game/logic/game_rules.dart';
import 'package:color_sort_puzzle_kids/features/game/models/tube_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GameRules', () {
    test('canPourShouldReturnTrueWhenTargetIsEmpty', () {
      final source = TubeModel(colors: ['red', 'blue'], capacity: 4);
      final target = TubeModel(colors: [], capacity: 4);

      expect(GameRules.canPour(source, target), isTrue);
    });

    test('canPourShouldReturnFalseWhenTargetIsFull', () {
      final source = TubeModel(colors: ['red'], capacity: 4);
      final target = TubeModel(
        colors: ['blue', 'blue', 'green', 'green'],
        capacity: 4,
      );

      expect(GameRules.canPour(source, target), isFalse);
    });

    test('canPourShouldReturnTrueWhenTopColorsMatch', () {
      final source = TubeModel(colors: ['red', 'blue', 'blue'], capacity: 4);
      final target = TubeModel(colors: ['blue'], capacity: 4);

      expect(GameRules.canPour(source, target), isTrue);
    });

    test('canPourShouldReturnFalseWhenTopColorsDiffer', () {
      final source = TubeModel(colors: ['red'], capacity: 4);
      final target = TubeModel(colors: ['blue'], capacity: 4);

      expect(GameRules.canPour(source, target), isFalse);
    });

    test('canPourShouldReturnFalseWhenSourceIsEmpty', () {
      final source = TubeModel(colors: [], capacity: 4);
      final target = TubeModel(colors: [], capacity: 4);

      expect(GameRules.canPour(source, target), isFalse);
    });

    test('getPourableCountShouldReturnMatchingTopBlocks', () {
      final source = TubeModel(colors: ['red', 'blue', 'blue', 'blue'], capacity: 4);
      final target = TubeModel(colors: ['blue'], capacity: 4);

      expect(GameRules.getPourableCount(source, target), 3);
    });

    test('getPourableCountShouldRespectAvailableSpace', () {
      final source = TubeModel(colors: ['blue', 'blue', 'blue'], capacity: 4);
      final target = TubeModel(colors: ['blue', 'blue'], capacity: 4);

      expect(GameRules.getPourableCount(source, target), 2);
    });

    test('isTubeCompletedShouldReturnTrueWhenEmpty', () {
      final tube = TubeModel(colors: [], capacity: 4);
      expect(GameRules.isTubeCompleted(tube), isTrue);
    });

    test('isTubeCompletedShouldReturnTrueWhenSingleColorFull', () {
      final tube = TubeModel(colors: ['red', 'red', 'red', 'red'], capacity: 4);
      expect(GameRules.isTubeCompleted(tube), isTrue);
    });

    test('isTubeCompletedShouldReturnFalseWhenMixed', () {
      final tube = TubeModel(colors: ['red', 'blue'], capacity: 4);
      expect(GameRules.isTubeCompleted(tube), isFalse);
    });

    test('isLevelCompletedShouldReturnTrueWhenAllTubesAreSorted', () {
      final tubes = [
        TubeModel(colors: ['red', 'red', 'red', 'red'], capacity: 4),
        TubeModel(colors: ['blue', 'blue', 'blue', 'blue'], capacity: 4),
        TubeModel(colors: [], capacity: 4),
        TubeModel(colors: [], capacity: 4),
      ];

      expect(GameRules.isLevelCompleted(tubes), isTrue);
    });

    test('isLevelCompletedShouldReturnFalseWhenNotSorted', () {
      final tubes = [
        TubeModel(colors: ['red', 'blue'], capacity: 4),
        TubeModel(colors: ['blue', 'red'], capacity: 4),
        TubeModel(colors: [], capacity: 4),
        TubeModel(colors: [], capacity: 4),
      ];

      expect(GameRules.isLevelCompleted(tubes), isFalse);
    });
  });
}
