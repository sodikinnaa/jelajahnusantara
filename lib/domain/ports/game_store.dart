// Pure Dart persistence port. Implemented by DriftGameStore (data layer).
//
// Atomicity model: every multi-step mutation is expressed as ONE call to
// [GameStore.transaction]; the domain closure runs inside a single database
// transaction (all reads inside it see a consistent snapshot; any throw rolls
// back every write made through the [GameStoreTx]).
import '../engine/engine_api.dart';
import '../lives/lives_engine.dart';
import '../streak/streak_engine.dart';

class PlayerRecord {
  const PlayerRecord({
    required this.nickname,
    required this.avatarId,
    required this.totalXp,
    required this.coins,
    required this.totalCorrectAnswers,
    required this.dailyChallengesCompleted,
    required this.onboardedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String nickname;
  final String avatarId;
  final int totalXp;
  final int coins;
  final int totalCorrectAnswers;
  final int dailyChallengesCompleted;

  /// null => a progress row exists but onboarding was not completed.
  final DateTime? onboardedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  PlayerRecord copyWith({
    String? nickname,
    String? avatarId,
    int? totalXp,
    int? coins,
    int? totalCorrectAnswers,
    int? dailyChallengesCompleted,
    DateTime? onboardedAt,
    DateTime? updatedAt,
  }) => PlayerRecord(
    nickname: nickname ?? this.nickname,
    avatarId: avatarId ?? this.avatarId,
    totalXp: totalXp ?? this.totalXp,
    coins: coins ?? this.coins,
    totalCorrectAnswers: totalCorrectAnswers ?? this.totalCorrectAnswers,
    dailyChallengesCompleted:
        dailyChallengesCompleted ?? this.dailyChallengesCompleted,
    onboardedAt: onboardedAt ?? this.onboardedAt,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

/// Keyed by the stable content level id (survives reorder/insert/version).
class LevelProgressRecord {
  const LevelProgressRecord({
    required this.levelId,
    required this.bestCorrect,
    required this.totalQuestions,
    required this.stars,
    required this.isUnlocked,
    required this.isCompleted,
    required this.attempts,
    this.firstCompletedAt,
    this.lastPlayedAt,
  });

  factory LevelProgressRecord.empty(String levelId) => LevelProgressRecord(
    levelId: levelId,
    bestCorrect: 0,
    totalQuestions: 0,
    stars: 0,
    isUnlocked: false,
    isCompleted: false,
    attempts: 0,
  );

  final String levelId;
  final int bestCorrect;
  final int totalQuestions;
  final int stars;
  final bool isUnlocked;
  final bool isCompleted;
  final int attempts;
  final DateTime? firstCompletedAt;
  final DateTime? lastPlayedAt;

  bool get isPerfect =>
      isCompleted && totalQuestions > 0 && bestCorrect >= totalQuestions;
}

class LedgerEntry {
  const LedgerEntry({
    required this.transactionId,
    required this.idempotencyKey,
    required this.sourceType,
    required this.sourceId,
    required this.xpAmount,
    required this.coinAmount,
    required this.createdAt,
  });
  final String transactionId;
  final String idempotencyKey;

  /// e.g. level_completion, daily_challenge, streak_milestone, achievement,
  /// lives_refill.
  final String sourceType;
  final String sourceId;
  final int xpAmount;
  final int coinAmount;
  final DateTime createdAt;
}

enum SessionStatus { inProgress, completed, abandoned }

class SessionRecord {
  const SessionRecord({
    required this.sessionId,
    required this.kind,
    required this.levelId,
    required this.dateKey,
    required this.questionIds,
    required this.optionOrder,
    required this.status,
    required this.startedAt,
    required this.contentVersion,
    this.completedAt,
    this.resultJson,
  });

  final String sessionId;
  final SessionKind kind;
  final String? levelId;

  /// Calendar key fixed at session start (daily challenge reward date).
  final String? dateKey;
  final List<String> questionIds;

  /// questionId -> option ids in display order (persisted shuffle).
  final Map<String, List<String>> optionOrder;
  final SessionStatus status;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int contentVersion;

  /// Encoded SessionResult once completed (idempotent retry after restart).
  final String? resultJson;

  SessionRecord copyWith({
    SessionStatus? status,
    DateTime? completedAt,
    String? resultJson,
  }) => SessionRecord(
    sessionId: sessionId,
    kind: kind,
    levelId: levelId,
    dateKey: dateKey,
    questionIds: questionIds,
    optionOrder: optionOrder,
    status: status ?? this.status,
    startedAt: startedAt,
    contentVersion: contentVersion,
    completedAt: completedAt ?? this.completedAt,
    resultJson: resultJson ?? this.resultJson,
  );
}

class AnswerRecord {
  const AnswerRecord({
    required this.sessionId,
    required this.questionId,
    required this.selectedOptionId,
    required this.isCorrect,
    required this.livesLost,
    required this.outOfLives,
    required this.answeredAt,
  });
  final String sessionId;
  final String questionId;
  final String selectedOptionId;
  final bool isCorrect;
  final int livesLost;
  final bool outOfLives;
  final DateTime answeredAt;
}

class AchievementRecord {
  const AchievementRecord({
    required this.achievementId,
    required this.claimed,
    this.claimedAt,
  });
  final String achievementId;
  final bool claimed;
  final DateTime? claimedAt;
}

class DailyChallengeRecord {
  const DailyChallengeRecord({
    required this.dateKey,
    required this.sessionId,
    required this.seed,
    required this.totalQuestions,
    required this.score,
    required this.isCompleted,
    required this.rewardClaimed,
    this.completedAt,
  });
  final String dateKey;
  final String? sessionId;
  final int seed;
  final int totalQuestions;
  final int score;
  final bool isCompleted;
  final bool rewardClaimed;
  final DateTime? completedAt;
}

/// Operations available inside a transaction.
abstract interface class GameStoreTx {
  Future<PlayerRecord?> getPlayer();
  Future<void> putPlayer(PlayerRecord player);

  Future<LevelProgressRecord?> getLevelProgress(String levelId);
  Future<Map<String, LevelProgressRecord>> allLevelProgress();
  Future<void> putLevelProgress(LevelProgressRecord record);

  /// Lives counter + regen anchor + last known wall clock.
  Future<LivesState?> getLives();
  Future<void> putLives(LivesState state);

  Future<StreakState?> getStreak();
  Future<void> putStreak(StreakState state);

  Future<LedgerEntry?> ledgerByKey(String idempotencyKey);
  Future<List<LedgerEntry>> allLedger();

  /// Throws if the idempotency key already exists (UNIQUE constraint).
  Future<void> insertLedger(LedgerEntry entry);

  Future<SessionRecord?> getSession(String sessionId);
  Future<List<SessionRecord>> sessionsWithStatus(SessionStatus status);
  Future<void> putSession(SessionRecord session);

  Future<AnswerRecord?> getAnswer(String sessionId, String questionId);
  Future<List<AnswerRecord>> answersFor(String sessionId);

  /// Inserts the answer; returns false (and writes nothing) when an answer
  /// for (sessionId, questionId) already exists.
  Future<bool> insertAnswer(AnswerRecord answer);

  Future<Map<String, AchievementRecord>> allAchievements();
  Future<void> putAchievement(AchievementRecord record);

  Future<DailyChallengeRecord?> getDaily(String dateKey);
  Future<void> putDaily(DailyChallengeRecord record);

  Future<String?> getMeta(String key);
  Future<void> putMeta(String key, String value);
}

abstract interface class GameStore {
  /// Runs [action] in ONE database transaction (all-or-nothing).
  Future<T> transaction<T>(Future<T> Function(GameStoreTx tx) action);

  /// Wipes all progress tables in one transaction.
  Future<void> resetAll();

  Future<void> close();
}
