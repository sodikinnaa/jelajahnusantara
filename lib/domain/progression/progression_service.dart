import '../config/game_config.dart';
import '../engine/engine_api.dart';

/// Maps cumulative XP to a player level using policy thresholds. Beyond the
/// configured list, the last delta repeats.
class ProgressionService {
  const ProgressionService(this.policy);
  final ProgressionPolicy policy;

  /// Cumulative XP needed for player level [level] (1-based).
  int thresholdFor(int level) {
    final t = policy.levelXpThresholds;
    if (level <= 1) return 0;
    if (level <= t.length) return t[level - 1];
    if (t.length < 2) return t.last; // single threshold: no further levels
    final delta = t.last - t[t.length - 2];
    return t.last + delta * (level - t.length);
  }

  PlayerLevelInfo infoFor(int totalXp) {
    final xp = totalXp < 0 ? 0 : totalXp;
    final t = policy.levelXpThresholds;
    var level = 1;
    if (t.length < 2) {
      return PlayerLevelInfo(
        level: 1,
        totalXp: xp,
        currentLevelFloorXp: 0,
        nextLevelXp: 0,
      );
    }
    while (thresholdFor(level + 1) <= xp) {
      level++;
    }
    return PlayerLevelInfo(
      level: level,
      totalXp: xp,
      currentLevelFloorXp: thresholdFor(level),
      nextLevelXp: thresholdFor(level + 1),
    );
  }
}
