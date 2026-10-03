// Pure Dart. Generic achievement metrics; no topic knowledge.
import '../engine/engine_api.dart';
import '../models/content.dart';

abstract final class AchievementCriteria {
  static const levelsCompleted = 'levels_completed';
  static const perfectLevels = 'perfect_levels';
  static const correctAnswers = 'correct_answers';
  static const streakDays = 'streak_days'; // longest streak
  static const dailyChallengesCompleted = 'daily_challenges_completed';
  static const totalXp = 'total_xp';

  static const known = {
    levelsCompleted,
    perfectLevels,
    correctAnswers,
    streakDays,
    dailyChallengesCompleted,
    totalXp,
  };
}

class AchievementMetrics {
  const AchievementMetrics({
    required this.levelsCompleted,
    required this.perfectLevels,
    required this.correctAnswers,
    required this.longestStreak,
    required this.dailyChallengesCompleted,
    required this.totalXp,
  });

  static const zero = AchievementMetrics(
    levelsCompleted: 0,
    perfectLevels: 0,
    correctAnswers: 0,
    longestStreak: 0,
    dailyChallengesCompleted: 0,
    totalXp: 0,
  );

  final int levelsCompleted;
  final int perfectLevels;
  final int correctAnswers;
  final int longestStreak;
  final int dailyChallengesCompleted;
  final int totalXp;

  int valueFor(String criteriaType) => switch (criteriaType) {
    AchievementCriteria.levelsCompleted => levelsCompleted,
    AchievementCriteria.perfectLevels => perfectLevels,
    AchievementCriteria.correctAnswers => correctAnswers,
    AchievementCriteria.streakDays => longestStreak,
    AchievementCriteria.dailyChallengesCompleted => dailyChallengesCompleted,
    AchievementCriteria.totalXp => totalXp,
    _ => 0,
  };
}

class AchievementEvaluator {
  const AchievementEvaluator();

  AchievementView evaluate(
    AchievementDef def,
    AchievementMetrics metrics, {
    required bool claimed,
  }) {
    final raw = metrics.valueFor(def.criteriaType);
    final current = raw > def.targetCount ? def.targetCount : raw;
    final state = claimed
        ? AchievementState.claimed
        : (raw >= def.targetCount
              ? AchievementState.claimable
              : AchievementState.inProgress);
    return AchievementView(def: def, current: current, state: state);
  }

  List<AchievementView> evaluateAll(
    List<AchievementDef> defs,
    AchievementMetrics metrics,
    Set<String> claimedIds,
  ) => [
    for (final d in defs)
      evaluate(d, metrics, claimed: claimedIds.contains(d.id)),
  ];

  /// Achievements that are claimable with [after] but were not with [before].
  List<AchievementView> newlyClaimable(
    List<AchievementDef> defs,
    AchievementMetrics before,
    AchievementMetrics after,
    Set<String> claimedIds,
  ) {
    final result = <AchievementView>[];
    for (final d in defs) {
      if (claimedIds.contains(d.id)) continue;
      final was = before.valueFor(d.criteriaType) >= d.targetCount;
      final now = after.valueFor(d.criteriaType) >= d.targetCount;
      if (!was && now) result.add(evaluate(d, after, claimed: false));
    }
    return result;
  }
}
