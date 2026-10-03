// Pure Dart. THE contract between presentation (Riverpod controllers) and the
// domain. Presentation must only call [EduQuestEngine]; it never reads JSON,
// SQL, clocks or computes rewards itself.
//
// Implemented by the domain/data worker as `DefaultEduQuestEngine`
// (lib/domain/engine/default_engine.dart) on top of repository ports.
// UI widget tests may use a fake implementing this interface.

import '../config/game_config.dart';
import '../models/content.dart';

// ---------------------------------------------------------------------------
// Read models
// ---------------------------------------------------------------------------

class PlayerProfile {
  const PlayerProfile({
    required this.nickname,
    required this.avatarId,
    required this.totalXp,
    required this.coins,
  });
  final String nickname;
  final String avatarId;
  final int totalXp;
  final int coins;
}

class PlayerLevelInfo {
  const PlayerLevelInfo({
    required this.level,
    required this.totalXp,
    required this.currentLevelFloorXp,
    required this.nextLevelXp,
  });
  final int level;
  final int totalXp;
  final int currentLevelFloorXp;
  final int nextLevelXp;

  /// 0..1 progress inside the current player level.
  double get fraction {
    final span = nextLevelXp - currentLevelFloorXp;
    if (span <= 0) return 1;
    return ((totalXp - currentLevelFloorXp) / span).clamp(0, 1).toDouble();
  }
}

class LivesView {
  const LivesView({
    required this.enabled,
    required this.current,
    required this.max,
    required this.secondsToNextLife,
    required this.refillCostCoins,
    required this.canAffordRefill,
    required this.clockRollbackDetected,
  });

  /// When false the UI hides hearts and never blocks quizzes.
  final bool enabled;
  final int current;
  final int max;

  /// null when full, regen disabled, or frozen by clock rollback.
  final int? secondsToNextLife;

  /// null => refill disabled by policy.
  final int? refillCostCoins;
  final bool canAffordRefill;
  final bool clockRollbackDetected;
}

class StreakView {
  const StreakView({
    required this.enabled,
    required this.current,
    required this.longest,
    required this.completedToday,
  });
  final bool enabled;
  final int current;
  final int longest;
  final bool completedToday;
}

enum LevelStatus { locked, unlocked, completed }

class LevelNode {
  const LevelNode({
    required this.level,
    required this.status,
    required this.stars,
    required this.block,
    required this.requiredLevelTitle,
  });
  final Level level;
  final LevelStatus status;
  final int stars; // best, 0..3, non-regressive
  /// Non-null => quiz cannot start (e.g. unsupported question type).
  final LevelBlock? block;

  /// Title of the level that must be completed first (for locked tooltip).
  final String? requiredLevelTitle;
}

class ChapterView {
  const ChapterView({
    required this.chapter,
    required this.levels,
    required this.completedCount,
    required this.isUnlocked,
  });
  final Chapter chapter;
  final List<LevelNode> levels;
  final int completedCount;
  final bool isUnlocked;
  double get progress => levels.isEmpty ? 0 : completedCount / levels.length;
}

class HomeSummary {
  const HomeSummary({
    required this.appName,
    required this.currencyName,
    required this.profile,
    required this.playerLevel,
    required this.lives,
    required this.streak,
    required this.continueLevel,
    required this.allLevelsCompleted,
    required this.overallProgress,
    required this.dailyChallengeAvailable,
    required this.claimableAchievements,
    required this.features,
    required this.policyIsProvisional,
  });
  final String appName;
  final String currencyName;
  final PlayerProfile profile;
  final PlayerLevelInfo playerLevel;
  final LivesView lives;
  final StreakView streak;

  /// Lowest unlocked & not completed level; null when all completed.
  final LevelNode? continueLevel;
  final bool allLevelsCompleted;
  final double overallProgress; // 0..1 over all levels
  final bool dailyChallengeAvailable;
  final int claimableAchievements;
  final FeatureFlags features;
  final bool policyIsProvisional;
}

class LessonView {
  const LessonView({
    required this.level,
    required this.chapter,
    required this.lesson,
    required this.levelBlock,
    required this.lives,
  });
  final Level level;
  final Chapter chapter;
  final Lesson lesson;

  /// Lesson is ALWAYS readable. This only informs the "Mulai Kuis" button.
  final LevelBlock? levelBlock;
  final LivesView lives;
}

// ---------------------------------------------------------------------------
// Quiz session
// ---------------------------------------------------------------------------

enum SessionKind { level, dailyChallenge }

/// A persisted session (id created and stored BEFORE the first question).
class QuizSessionView {
  const QuizSessionView({
    required this.sessionId,
    required this.kind,
    required this.levelId,
    required this.title,
    required this.questions,
    required this.answered,
    required this.lives,
    required this.dateKey,
  });
  final String sessionId;
  final SessionKind kind;
  final String? levelId;
  final String title;

  /// Presentation order; options already in display order (may be shuffled,
  /// identities preserved by option id).
  final List<ChoiceQuestion> questions;

  /// questionId -> feedback for already-answered questions (resume/retry).
  final Map<String, AnswerFeedback> answered;
  final LivesView lives;

  /// Daily challenge calendar key fixed at session start (YYYY-MM-DD).
  final String? dateKey;
}

sealed class StartQuizResult {
  const StartQuizResult();
}

class QuizStarted extends StartQuizResult {
  const QuizStarted(this.session);
  final QuizSessionView session;
}

class QuizBlockedNoLives extends StartQuizResult {
  const QuizBlockedNoLives(this.lives);
  final LivesView lives;
}

class QuizBlockedLocked extends StartQuizResult {
  const QuizBlockedLocked({required this.requiredLevelTitle});
  final String? requiredLevelTitle;
}

class QuizBlockedContent extends StartQuizResult {
  const QuizBlockedContent(this.block);
  final LevelBlock block;
}

class QuizBlockedDailyDone extends StartQuizResult {
  const QuizBlockedDailyDone();
}

class QuizBlockedFeatureDisabled extends StartQuizResult {
  const QuizBlockedFeatureDisabled();
}

class AnswerFeedback {
  const AnswerFeedback({
    required this.questionId,
    required this.selectedOptionId,
    required this.correctOptionId,
    required this.isCorrect,
    required this.explanation,
    required this.xpPreview,
    required this.livesLost,
    required this.livesAfter,
    required this.outOfLives,
    required this.isLastQuestion,
  });
  final String questionId;
  final String selectedOptionId;
  final String correctOptionId;
  final bool isCorrect;
  final String explanation;

  /// Informational (e.g. +10 XP). Actual XP is only granted at completion.
  final int xpPreview;
  final int livesLost; // 0 or 1
  final LivesView livesAfter;

  /// True when lives hit 0 and policy ended the session (session abandoned).
  final bool outOfLives;
  final bool isLastQuestion;
}

class RewardLine {
  const RewardLine({
    required this.label,
    required this.xp,
    required this.coins,
  });
  final String label; // e.g. "Jawaban benar", "Bonus sempurna", "Streak 3 hari"
  final int xp;
  final int coins;
}

class SessionResult {
  const SessionResult({
    required this.sessionId,
    required this.kind,
    required this.levelId,
    required this.title,
    required this.correct,
    required this.total,
    required this.stars,
    required this.passed,
    required this.isReplay,
    required this.totalXp,
    required this.totalCoins,
    required this.lines,
    required this.playerLevelBefore,
    required this.playerLevelAfter,
    required this.nextLevelId,
    required this.nextLevelUnlocked,
    required this.newlyClaimableAchievements,
    required this.streak,
    required this.alreadyApplied,
  });
  final String sessionId;
  final SessionKind kind;
  final String? levelId;
  final String title;
  final int correct;
  final int total;
  final int stars;
  final bool passed;
  final bool isReplay;
  final int totalXp;
  final int totalCoins;
  final List<RewardLine> lines;
  final PlayerLevelInfo playerLevelBefore;
  final PlayerLevelInfo playerLevelAfter;
  bool get leveledUp => playerLevelAfter.level > playerLevelBefore.level;
  final String? nextLevelId;
  final bool nextLevelUnlocked;
  final List<AchievementView> newlyClaimableAchievements;
  final StreakView streak;

  /// True when this call found the reward already committed (idempotent
  /// retry): balances were NOT changed again.
  final bool alreadyApplied;
}

// ---------------------------------------------------------------------------
// Achievements, daily challenge, profile
// ---------------------------------------------------------------------------

enum AchievementState { inProgress, claimable, claimed }

class AchievementView {
  const AchievementView({
    required this.def,
    required this.current,
    required this.state,
  });
  final AchievementDef def;
  final int current; // clamped to target
  final AchievementState state;
}

sealed class ClaimResult {
  const ClaimResult();
}

class ClaimSucceeded extends ClaimResult {
  const ClaimSucceeded({required this.coins, required this.xp});
  final int coins;
  final int xp;
}

class ClaimAlreadyClaimed extends ClaimResult {
  const ClaimAlreadyClaimed();
}

class ClaimNotEligible extends ClaimResult {
  const ClaimNotEligible();
}

class DailyChallengeStatus {
  const DailyChallengeStatus({
    required this.enabled,
    required this.dateKey,
    required this.questionCount,
    required this.rewardXp,
    required this.rewardCoins,
    required this.completedToday,
    required this.secondsUntilReset,
  });
  final bool enabled;
  final String dateKey;
  final int questionCount;
  final int rewardXp;
  final int rewardCoins;
  final bool completedToday;
  final int secondsUntilReset;
}

class ProfileSummary {
  const ProfileSummary({
    required this.profile,
    required this.playerLevel,
    required this.levelsCompleted,
    required this.totalLevels,
    required this.totalStars,
    required this.longestStreak,
    required this.currentStreak,
    required this.availableAvatarIds,
  });
  final PlayerProfile profile;
  final PlayerLevelInfo playerLevel;
  final int levelsCompleted;
  final int totalLevels;
  final int totalStars;
  final int longestStreak;
  final int currentStreak;
  final List<String> availableAvatarIds;
}

sealed class RefillResult {
  const RefillResult();
}

class RefillSucceeded extends RefillResult {
  const RefillSucceeded(this.lives);
  final LivesView lives;
}

class RefillInsufficientCoins extends RefillResult {
  const RefillInsufficientCoins();
}

class RefillNotAvailable extends RefillResult {
  const RefillNotAvailable(); // disabled by policy, lives disabled, or full
}

/// Validation failure for nickname input.
class NicknameInvalid implements Exception {
  const NicknameInvalid(this.message);
  final String message;
  @override
  String toString() => message;
}

class ContentInfo {
  const ContentInfo({
    required this.appName,
    required this.engineVersion,
    required this.contentPackId,
    required this.contentVersion,
    required this.schemaVersion,
    required this.review,
    required this.policyStatus,
    required this.issues,
  });
  final String appName;
  final String engineVersion;
  final String contentPackId;
  final int contentVersion;
  final String schemaVersion;
  final ReviewInfo review;
  final String policyStatus;
  final List<ContentIssue> issues;
}

// ---------------------------------------------------------------------------
// Engine facade
// ---------------------------------------------------------------------------

abstract interface class EduQuestEngine {
  GameConfig get config;
  ContentPack get content;

  /// True when a local player profile exists (onboarding done). The DB is
  /// the source of truth, not SharedPreferences.
  Future<bool> hasPlayer();

  /// Validates & normalises nickname (trim, 3–20 chars, letters/digits/space;
  /// empty => policy default). Throws [NicknameInvalid].
  Future<void> completeOnboarding({
    required String nickname,
    required String avatarId,
  });

  Future<HomeSummary> loadHome();
  Future<List<ChapterView>> loadChapters();
  Future<ChapterView> loadChapter(String chapterId);
  Future<LevelNode> loadLevel(String levelId);

  /// Never blocked by lives. Throws StateError for unknown level id.
  Future<LessonView> loadLesson(String levelId);

  /// Creates & persists a new session (stable id) after lock/lives/content
  /// checks. Any stale in-progress session for the same level is abandoned.
  Future<StartQuizResult> startLevelQuiz(String levelId);
  Future<StartQuizResult> startDailyChallenge();

  /// Re-open a persisted session (e.g. after navigation). null if unknown.
  Future<QuizSessionView?> loadSession(String sessionId);

  /// Idempotent per (sessionId, questionId): a second call returns the stored
  /// feedback and does NOT decrement lives again.
  Future<AnswerFeedback> submitAnswer({
    required String sessionId,
    required String questionId,
    required String optionId,
  });

  /// Atomic completion/claim/unlock with idempotency key
  /// `{gameId}:{sessionId}:{rewardKind}`. Safe to call repeatedly (retry,
  /// double tap, app restart): returns the same result, alreadyApplied=true.
  /// Throws StateError when not all questions are answered.
  Future<SessionResult> completeSession(String sessionId);

  Future<void> abandonSession(String sessionId);

  Future<LivesView> loadLives();
  Future<RefillResult> refillLivesWithCoins();

  Future<DailyChallengeStatus> loadDailyChallenge();

  Future<List<AchievementView>> loadAchievements();

  /// Single claim per achievement (ledger key `{gameId}:achievement:{id}`).
  Future<ClaimResult> claimAchievement(String achievementId);

  Future<ProfileSummary> loadProfile();
  Future<void> updateProfile({
    required String nickname,
    required String avatarId,
  });

  ContentInfo contentInfo();

  /// Wipes all local progress (settings prefs are handled by presentation).
  Future<void> resetProgress();
}
