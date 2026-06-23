import '../../features/game/models/level_model.dart';

class LevelValidator {
  LevelValidator._();

  static bool isValid(LevelModel level) {
    if (level.id < 1) return false;
    if (level.capacity < 1) return false;
    if (level.tubes.isEmpty) return false;

    for (final tube in level.tubes) {
      if (tube.length > level.capacity) return false;
    }

    final colorCounts = <String, int>{};
    for (final tube in level.tubes) {
      for (final color in tube) {
        colorCounts[color] = (colorCounts[color] ?? 0) + 1;
      }
    }

    for (final count in colorCounts.values) {
      if (count != level.capacity) return false;
    }

    return true;
  }
}
