import '../config/game_config.dart';
import '../time/clock.dart';

class StreakState {
  const StreakState({
    required this.current,
    required this.longest,
    this.lastDateKey,
    this.runStartDateKey,
  });

  static const empty = StreakState(current: 0, longest: 0);

  final int current;
  final int longest;
  final String? lastDateKey;

  /// First calendar day of the current run (milestone idempotency scope).
  final String? runStartDateKey;
}

class StreakUpdate {
  const StreakUpdate({
    required this.state,
    required this.changed,
    required this.reachedMilestones,
  });
  final StreakState state;
  final bool changed;
  final List<StreakMilestone> reachedMilestones;
}

/// Calendar-date streak rules (keys are `YYYY-MM-DD`, device-local).
class StreakEngine {
  const StreakEngine(this.policy);
  final StreakPolicy policy;

  static String milestoneKey(String gameId, String runStart, int days) =>
      '$gameId:streak:$runStart:$days';

  StreakUpdate recordActivity(StreakState s, String todayKey) {
    final last = s.lastDateKey;
    int current;
    String runStart;
    if (last == null) {
      current = 1;
      runStart = todayKey;
    } else {
      final diff = daysBetweenKeys(last, todayKey);
      if (diff <= 0) {
        // Same day (or calendar went backwards): never double count.
        return StreakUpdate(state: s, changed: false, reachedMilestones: []);
      } else if (diff == 1) {
        current = s.current + 1;
        runStart = s.runStartDateKey ?? todayKey;
      } else {
        current = 1;
        runStart = todayKey;
      }
    }
    final next = StreakState(
      current: current,
      longest: current > s.longest ? current : s.longest,
      lastDateKey: todayKey,
      runStartDateKey: runStart,
    );
    return StreakUpdate(
      state: next,
      changed: true,
      reachedMilestones: [
        for (final m in policy.milestones)
          if (m.days == current) m,
      ],
    );
  }

  /// Streak shown to the player: 0 once a day has been missed.
  int displayCurrent(StreakState s, String todayKey) {
    final last = s.lastDateKey;
    if (last == null) return 0;
    final diff = daysBetweenKeys(last, todayKey);
    return (diff == 0 || diff == 1) ? s.current : 0;
  }

  bool completedToday(StreakState s, String todayKey) =>
      s.lastDateKey == todayKey;
}
