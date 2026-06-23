import '../models/tube_model.dart';

class GameRules {
  GameRules._();

  static bool canPour(TubeModel source, TubeModel target) {
    if (source.isEmpty || target.isFull) return false;
    if (source == target) return false;

    final sourceTop = source.topColor;
    if (sourceTop == null) return false;

    if (target.isEmpty) return true;
    return target.topColor == sourceTop;
  }

  static int getPourableCount(TubeModel source, TubeModel target) {
    if (!canPour(source, target)) return 0;

    final topColor = source.topColor!;
    var count = 0;
    for (var i = source.colors.length - 1; i >= 0; i--) {
      if (source.colors[i] != topColor) break;
      count++;
    }

    final space = target.availableSpace;
    return count.clamp(0, space);
  }

  static bool isTubeCompleted(TubeModel tube) {
    if (tube.isEmpty) return true;
    if (!tube.isFull) return false;
    final first = tube.colors.first;
    return tube.colors.every((c) => c == first);
  }

  static bool isLevelCompleted(List<TubeModel> tubes) {
    return tubes.every(isTubeCompleted);
  }
}
