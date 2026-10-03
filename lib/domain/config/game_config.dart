// Pure Dart. No Flutter / Drift imports allowed in lib/domain/**.
//
// CONTRACT (parent-owned shape, implementation by domain/data worker):
// Every gameplay number lives here and is loaded from the content pack's
// config.json. Nothing in domain or widgets may hardcode these values.
//
// IMPORTANT: Values in assets/content/*/config.json under "policy" are
// PROVISIONAL DEMO VALUES (policy.status == "provisional_demo"). The product
// owner has NOT approved threshold/unlock, replay rewards, life regeneration,
// refill cost, game-over behaviour, timezone policy, or hint/skip.

/// Feature switches. [adsEnabled] must be false for V1; the engine refuses to
/// boot a V1 build where it is true (see GameConfigValidator in data layer).
class FeatureFlags {
  const FeatureFlags({
    required this.xpEnabled,
    required this.livesEnabled,
    required this.streakEnabled,
    required this.achievementEnabled,
    required this.dailyChallengeEnabled,
    required this.adsEnabled,
  });

  final bool xpEnabled;
  final bool livesEnabled;
  final bool streakEnabled;
  final bool achievementEnabled;
  final bool dailyChallengeEnabled;
  final bool adsEnabled;
}

/// A ratio expressed as integers so comparisons never use floating point.
/// `correct / total >= numerator / denominator`  <=>
/// `correct * denominator >= total * numerator`.
/// 70% is Fraction(70, 100); 2 of 3 is Fraction(2, 3). They are NOT equal.
class Fraction {
  const Fraction(this.numerator, this.denominator)
    : assert(denominator > 0),
      assert(numerator >= 0);

  final int numerator;
  final int denominator;

  bool isMetBy({required int correct, required int total}) {
    if (total <= 0) return false;
    return correct * denominator >= total * numerator;
  }
}

/// Pass rule deciding whether a level attempt counts as "completed" and
/// unlocks the next level. Provisional.
class PassPolicy {
  const PassPolicy({required this.minRatio});
  final Fraction minRatio;
}

/// Star thresholds (ratio of correct answers). Provisional.
class StarPolicy {
  const StarPolicy({
    required this.threeStars,
    required this.twoStars,
    required this.oneStar,
  });
  final Fraction threeStars;
  final Fraction twoStars;
  final Fraction oneStar;
}

class RewardPolicy {
  const RewardPolicy({
    required this.xpPerCorrectAnswer,
    required this.levelCompleteXp,
    required this.perfectBonusXp,
    required this.perfectBonusCoins,
    required this.replayXpPercent,
    required this.replayCoinPercent,
    required this.awardCorrectAnswerXpOnFail,
  });

  final int xpPerCorrectAnswer;

  /// Added on a passing attempt (on top of per-correct XP). The level's own
  /// `xpReward` in levels.json overrides this when present.
  final int levelCompleteXp;
  final int perfectBonusXp;
  final int perfectBonusCoins;

  /// Applied to the whole computed reward when the level was already
  /// completed before this session (replay). Provisional (unapproved).
  final int replayXpPercent;
  final int replayCoinPercent;

  /// Whether a failing attempt still earns per-correct-answer XP. Provisional.
  final bool awardCorrectAnswerXpOnFail;
}

enum OutOfLivesBehavior {
  /// Session is ended (abandoned) when lives reach 0. Provisional; the
  /// pause/resume alternative is a pending product decision.
  endSession,
}

class LivesPolicy {
  const LivesPolicy({
    required this.maxLives,
    required this.regenerationSeconds,
    required this.refillCostCoins,
    required this.outOfLivesBehavior,
    required this.startingLives,
  });

  final int maxLives;

  /// null => time regeneration disabled.
  final int? regenerationSeconds;

  /// null => coin refill disabled.
  final int? refillCostCoins;
  final OutOfLivesBehavior outOfLivesBehavior;
  final int startingLives;
}

class ProgressionPolicy {
  const ProgressionPolicy({required this.levelXpThresholds});

  /// Cumulative XP required to reach player level index+1.
  /// e.g. [0, 100, 250, 450] => L1 at 0, L2 at 100, L3 at 250, L4 at 450.
  /// Beyond the list, the last delta repeats.
  final List<int> levelXpThresholds;
}

class StreakMilestone {
  const StreakMilestone({
    required this.days,
    required this.rewardXp,
    required this.rewardCoins,
  });
  final int days;
  final int rewardXp;
  final int rewardCoins;
}

class StreakPolicy {
  const StreakPolicy({required this.milestones});
  final List<StreakMilestone> milestones;
}

class DailyChallengePolicy {
  const DailyChallengePolicy({
    required this.questionCount,
    required this.rewardXp,
    required this.rewardCoins,
    required this.consumesLives,
  });
  final int questionCount;
  final int rewardXp;
  final int rewardCoins;

  /// PRD invariant: false. Kept explicit so the rule is visible in config.
  final bool consumesLives;
}

class QuizPolicy {
  const QuizPolicy({
    required this.shuffleOptions,
    required this.hintEnabled,
    required this.skipEnabled,
  });
  final bool shuffleOptions;

  /// Hint/skip semantics & costs are UNAPPROVED. V1 ships them disabled; the
  /// UI must hide the buttons when false. No domain implementation yet.
  final bool hintEnabled;
  final bool skipEnabled;
}

class OnboardingPolicy {
  const OnboardingPolicy({
    required this.startingCoins,
    required this.defaultNickname,
    required this.avatarIds,
  });
  final int startingCoins;
  final String defaultNickname;
  final List<String> avatarIds;
}

/// Calendar policy: which "day" an event belongs to. Provisional: device
/// local calendar date (YYYY-MM-DD), day boundary at local 00:00.
enum CalendarPolicy { deviceLocalDate }

class GameplayPolicy {
  const GameplayPolicy({
    required this.status,
    required this.pass,
    required this.stars,
    required this.rewards,
    required this.lives,
    required this.progression,
    required this.streak,
    required this.dailyChallenge,
    required this.quiz,
    required this.onboarding,
    required this.calendar,
  });

  /// e.g. "provisional_demo". UI shows a "nilai demo sementara" label when
  /// [isProvisional].
  final String status;
  bool get isProvisional => status != 'approved';

  final PassPolicy pass;
  final StarPolicy stars;
  final RewardPolicy rewards;
  final LivesPolicy lives;
  final ProgressionPolicy progression;
  final StreakPolicy streak;
  final DailyChallengePolicy dailyChallenge;
  final QuizPolicy quiz;
  final OnboardingPolicy onboarding;
  final CalendarPolicy calendar;
}

class GameConfig {
  const GameConfig({
    required this.gameId,
    required this.appName,
    required this.tagline,
    required this.contentPackId,
    required this.brandPackId,
    required this.contentVersion,
    required this.schemaVersion,
    required this.currencyName,
    required this.features,
    required this.policy,
  });

  final String gameId;
  final String appName;
  final String tagline;
  final String contentPackId;
  final String brandPackId;
  final int contentVersion;
  final String schemaVersion;
  final String currencyName;
  final FeatureFlags features;
  final GameplayPolicy policy;
}
