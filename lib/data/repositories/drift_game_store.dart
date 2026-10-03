// Drift implementation of the domain [GameStore] port.
import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/engine/engine_api.dart';
import '../../domain/lives/lives_engine.dart';
import '../../domain/ports/game_store.dart';
import '../../domain/streak/streak_engine.dart';
import '../db/app_database.dart';

const _singletonId = 'local';
const _lastKnownWallClockKey = 'last_known_wall_clock';

int _ms(DateTime t) => t.millisecondsSinceEpoch;
int? _msN(DateTime? t) => t?.millisecondsSinceEpoch;
DateTime _dt(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);
DateTime? _dtN(int? ms) => ms == null ? null : _dt(ms);

String _kindToDb(SessionKind k) => switch (k) {
  SessionKind.level => 'level',
  SessionKind.dailyChallenge => 'daily_challenge',
};
SessionKind _kindFromDb(String s) => switch (s) {
  'daily_challenge' => SessionKind.dailyChallenge,
  _ => SessionKind.level,
};
String _statusToDb(SessionStatus s) => switch (s) {
  SessionStatus.inProgress => 'in_progress',
  SessionStatus.completed => 'completed',
  SessionStatus.abandoned => 'abandoned',
};
SessionStatus _statusFromDb(String s) => switch (s) {
  'completed' => SessionStatus.completed,
  'abandoned' => SessionStatus.abandoned,
  _ => SessionStatus.inProgress,
};

/// [debugFaultHook] is a test seam: it is invoked with the operation name
/// (e.g. "insertLedger") after each successful write inside a transaction.
/// Throwing from it simulates a crash mid-transaction (=> full rollback).
class DriftGameStore implements GameStore {
  DriftGameStore(this.db, {this.debugFaultHook});

  final AppDatabase db;
  final void Function(String operation)? debugFaultHook;

  @override
  Future<T> transaction<T>(Future<T> Function(GameStoreTx tx) action) =>
      db.transaction(() => action(_DriftTx(db, debugFaultHook)));

  @override
  Future<void> resetAll() => db.transaction(() async {
    // Children first (session_answers -> quiz_sessions FK).
    await db.delete(db.sessionAnswers).go();
    await db.delete(db.quizSessions).go();
    await db.delete(db.rewardLedger).go();
    await db.delete(db.levelProgress).go();
    await db.delete(db.playerProgress).go();
    await db.delete(db.livesTimer).go();
    await db.delete(db.streakRecord).go();
    await db.delete(db.achievementProgress).go();
    await db.delete(db.dailyChallengeRecordTable).go();
    await db.delete(db.appMeta).go();
  });

  @override
  Future<void> close() => db.close();
}

class _DriftTx implements GameStoreTx {
  _DriftTx(this.db, this.hook);
  final AppDatabase db;
  final void Function(String operation)? hook;

  void _wrote(String op) => hook?.call(op);

  // Player -----------------------------------------------------------------

  @override
  Future<PlayerRecord?> getPlayer() async {
    final r = await (db.select(
      db.playerProgress,
    )..where((t) => t.id.equals(_singletonId))).getSingleOrNull();
    if (r == null) return null;
    return PlayerRecord(
      nickname: r.nickname,
      avatarId: r.avatarId,
      totalXp: r.totalXp,
      coins: r.coins,
      totalCorrectAnswers: r.totalCorrectAnswers,
      dailyChallengesCompleted: r.dailyChallengesCompleted,
      onboardedAt: _dtN(r.onboardedAt),
      createdAt: _dt(r.createdAt),
      updatedAt: _dt(r.updatedAt),
    );
  }

  @override
  Future<void> putPlayer(PlayerRecord p) async {
    await db
        .into(db.playerProgress)
        .insertOnConflictUpdate(
          PlayerProgressCompanion.insert(
            id: _singletonId,
            nickname: p.nickname,
            avatarId: p.avatarId,
            totalXp: Value(p.totalXp),
            coins: Value(p.coins),
            totalCorrectAnswers: Value(p.totalCorrectAnswers),
            dailyChallengesCompleted: Value(p.dailyChallengesCompleted),
            onboardedAt: Value(_msN(p.onboardedAt)),
            createdAt: _ms(p.createdAt),
            updatedAt: _ms(p.updatedAt),
          ),
        );
    _wrote('putPlayer');
  }

  // Level progress -----------------------------------------------------------

  LevelProgressRecord _level(DbLevelProgress r) => LevelProgressRecord(
    levelId: r.levelId,
    bestCorrect: r.bestCorrect,
    totalQuestions: r.totalQuestions,
    stars: r.stars,
    isUnlocked: r.isUnlocked,
    isCompleted: r.isCompleted,
    attempts: r.attempts,
    firstCompletedAt: _dtN(r.firstCompletedAt),
    lastPlayedAt: _dtN(r.lastPlayedAt),
  );

  @override
  Future<LevelProgressRecord?> getLevelProgress(String levelId) async {
    final r = await (db.select(
      db.levelProgress,
    )..where((t) => t.levelId.equals(levelId))).getSingleOrNull();
    return r == null ? null : _level(r);
  }

  @override
  Future<Map<String, LevelProgressRecord>> allLevelProgress() async {
    final rows = await db.select(db.levelProgress).get();
    return {for (final r in rows) r.levelId: _level(r)};
  }

  @override
  Future<void> putLevelProgress(LevelProgressRecord r) async {
    await db
        .into(db.levelProgress)
        .insertOnConflictUpdate(
          LevelProgressCompanion.insert(
            levelId: r.levelId,
            bestCorrect: Value(r.bestCorrect),
            totalQuestions: Value(r.totalQuestions),
            stars: Value(r.stars),
            isUnlocked: Value(r.isUnlocked),
            isCompleted: Value(r.isCompleted),
            attempts: Value(r.attempts),
            firstCompletedAt: Value(_msN(r.firstCompletedAt)),
            lastPlayedAt: Value(_msN(r.lastPlayedAt)),
          ),
        );
    _wrote('putLevelProgress');
  }

  // Lives ------------------------------------------------------------------

  @override
  Future<LivesState?> getLives() async {
    final r = await (db.select(
      db.livesTimer,
    )..where((t) => t.id.equals(_singletonId))).getSingleOrNull();
    if (r == null) return null;
    final last = await getMeta(_lastKnownWallClockKey);
    return LivesState(
      current: r.currentLives,
      regenAnchor: _dtN(r.regenAnchorAt),
      lastKnownWallClock: last == null ? null : _dt(int.parse(last)),
    );
  }

  @override
  Future<void> putLives(LivesState s) async {
    await db
        .into(db.livesTimer)
        .insertOnConflictUpdate(
          LivesTimerCompanion.insert(
            id: _singletonId,
            currentLives: s.current,
            regenAnchorAt: Value(_msN(s.regenAnchor)),
            updatedAt: _ms(s.lastKnownWallClock ?? DateTime.now()),
          ),
        );
    final last = s.lastKnownWallClock;
    if (last != null) {
      await putMeta(_lastKnownWallClockKey, _ms(last).toString());
    }
    _wrote('putLives');
  }

  // Streak -----------------------------------------------------------------

  @override
  Future<StreakState?> getStreak() async {
    final r = await (db.select(
      db.streakRecord,
    )..where((t) => t.id.equals(_singletonId))).getSingleOrNull();
    if (r == null) return null;
    return StreakState(
      current: r.currentStreak,
      longest: r.longestStreak,
      lastDateKey: r.lastCompletedDate,
      runStartDateKey: r.runStartDate,
    );
  }

  @override
  Future<void> putStreak(StreakState s) async {
    await db
        .into(db.streakRecord)
        .insertOnConflictUpdate(
          StreakRecordCompanion.insert(
            id: _singletonId,
            currentStreak: Value(s.current),
            longestStreak: Value(s.longest),
            lastCompletedDate: Value(s.lastDateKey),
            runStartDate: Value(s.runStartDateKey),
            updatedAt: _ms(DateTime.now()),
          ),
        );
    _wrote('putStreak');
  }

  // Ledger -----------------------------------------------------------------

  LedgerEntry _entry(DbRewardLedger r) => LedgerEntry(
    transactionId: r.transactionId,
    idempotencyKey: r.idempotencyKey,
    sourceType: r.sourceType,
    sourceId: r.sourceId,
    xpAmount: r.xpAmount,
    coinAmount: r.coinAmount,
    createdAt: _dt(r.createdAt),
  );

  @override
  Future<LedgerEntry?> ledgerByKey(String key) async {
    final r = await (db.select(
      db.rewardLedger,
    )..where((t) => t.idempotencyKey.equals(key))).getSingleOrNull();
    return r == null ? null : _entry(r);
  }

  @override
  Future<List<LedgerEntry>> allLedger() async {
    final rows = await (db.select(
      db.rewardLedger,
    )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
    return rows.map(_entry).toList();
  }

  @override
  Future<void> insertLedger(LedgerEntry e) async {
    await db
        .into(db.rewardLedger)
        .insert(
          RewardLedgerCompanion.insert(
            transactionId: e.transactionId,
            idempotencyKey: e.idempotencyKey,
            sourceType: e.sourceType,
            sourceId: e.sourceId,
            xpAmount: e.xpAmount,
            coinAmount: e.coinAmount,
            createdAt: _ms(e.createdAt),
          ),
        );
    _wrote('insertLedger');
  }

  // Sessions ---------------------------------------------------------------

  SessionRecord _session(DbQuizSession r) {
    final order = (jsonDecode(r.optionOrder) as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, (v as List).cast<String>()),
    );
    return SessionRecord(
      sessionId: r.sessionId,
      kind: _kindFromDb(r.kind),
      levelId: r.levelId,
      dateKey: r.dateKey,
      questionIds: (jsonDecode(r.questionIds) as List).cast<String>(),
      optionOrder: order,
      status: _statusFromDb(r.status),
      startedAt: _dt(r.startedAt),
      completedAt: _dtN(r.completedAt),
      contentVersion: r.contentVersion,
      resultJson: r.resultJson,
    );
  }

  @override
  Future<SessionRecord?> getSession(String sessionId) async {
    final r = await (db.select(
      db.quizSessions,
    )..where((t) => t.sessionId.equals(sessionId))).getSingleOrNull();
    return r == null ? null : _session(r);
  }

  @override
  Future<List<SessionRecord>> sessionsWithStatus(SessionStatus status) async {
    final rows = await (db.select(
      db.quizSessions,
    )..where((t) => t.status.equals(_statusToDb(status)))).get();
    return rows.map(_session).toList();
  }

  @override
  Future<void> putSession(SessionRecord s) async {
    await db
        .into(db.quizSessions)
        .insertOnConflictUpdate(
          QuizSessionsCompanion.insert(
            sessionId: s.sessionId,
            kind: _kindToDb(s.kind),
            levelId: Value(s.levelId),
            dateKey: Value(s.dateKey),
            questionIds: jsonEncode(s.questionIds),
            optionOrder: jsonEncode(s.optionOrder),
            status: _statusToDb(s.status),
            startedAt: _ms(s.startedAt),
            completedAt: Value(_msN(s.completedAt)),
            contentVersion: s.contentVersion,
            resultJson: Value(s.resultJson),
          ),
        );
    _wrote('putSession');
  }

  // Answers ----------------------------------------------------------------

  AnswerRecord _answer(DbSessionAnswer r) => AnswerRecord(
    sessionId: r.sessionId,
    questionId: r.questionId,
    selectedOptionId: r.selectedOptionId,
    isCorrect: r.isCorrect,
    livesLost: r.livesLost,
    outOfLives: r.outOfLives,
    answeredAt: _dt(r.answeredAt),
  );

  @override
  Future<AnswerRecord?> getAnswer(String sessionId, String questionId) async {
    final r =
        await (db.select(db.sessionAnswers)..where(
              (t) =>
                  t.sessionId.equals(sessionId) &
                  t.questionId.equals(questionId),
            ))
            .getSingleOrNull();
    return r == null ? null : _answer(r);
  }

  @override
  Future<List<AnswerRecord>> answersFor(String sessionId) async {
    final rows =
        await (db.select(db.sessionAnswers)
              ..where((t) => t.sessionId.equals(sessionId))
              ..orderBy([(t) => OrderingTerm.asc(t.answeredAt)]))
            .get();
    return rows.map(_answer).toList();
  }

  @override
  Future<bool> insertAnswer(AnswerRecord a) async {
    if (await getAnswer(a.sessionId, a.questionId) != null) return false;
    await db
        .into(db.sessionAnswers)
        .insert(
          SessionAnswersCompanion.insert(
            sessionId: a.sessionId,
            questionId: a.questionId,
            selectedOptionId: a.selectedOptionId,
            isCorrect: a.isCorrect,
            livesLost: Value(a.livesLost),
            outOfLives: Value(a.outOfLives),
            answeredAt: _ms(a.answeredAt),
          ),
        );
    _wrote('insertAnswer');
    return true;
  }

  // Achievements -----------------------------------------------------------

  @override
  Future<Map<String, AchievementRecord>> allAchievements() async {
    final rows = await db.select(db.achievementProgress).get();
    return {
      for (final r in rows)
        r.achievementId: AchievementRecord(
          achievementId: r.achievementId,
          claimed: r.claimed,
          claimedAt: _dtN(r.claimedAt),
        ),
    };
  }

  @override
  Future<void> putAchievement(AchievementRecord r) async {
    await db
        .into(db.achievementProgress)
        .insertOnConflictUpdate(
          AchievementProgressCompanion.insert(
            achievementId: r.achievementId,
            claimed: Value(r.claimed),
            claimedAt: Value(_msN(r.claimedAt)),
          ),
        );
    _wrote('putAchievement');
  }

  // Daily challenge --------------------------------------------------------

  @override
  Future<DailyChallengeRecord?> getDaily(String dateKey) async {
    final r = await (db.select(
      db.dailyChallengeRecordTable,
    )..where((t) => t.dateKey.equals(dateKey))).getSingleOrNull();
    if (r == null) return null;
    return DailyChallengeRecord(
      dateKey: r.dateKey,
      sessionId: r.sessionId,
      seed: r.seed,
      totalQuestions: r.totalQuestions,
      score: r.score,
      isCompleted: r.isCompleted,
      rewardClaimed: r.rewardClaimed,
      completedAt: _dtN(r.completedAt),
    );
  }

  @override
  Future<void> putDaily(DailyChallengeRecord r) async {
    await db
        .into(db.dailyChallengeRecordTable)
        .insertOnConflictUpdate(
          DailyChallengeRecordTableCompanion.insert(
            dateKey: r.dateKey,
            sessionId: Value(r.sessionId),
            seed: r.seed,
            totalQuestions: r.totalQuestions,
            score: Value(r.score),
            isCompleted: Value(r.isCompleted),
            rewardClaimed: Value(r.rewardClaimed),
            completedAt: Value(_msN(r.completedAt)),
          ),
        );
    _wrote('putDaily');
  }

  // Meta -------------------------------------------------------------------

  @override
  Future<String?> getMeta(String key) async {
    final r = await (db.select(
      db.appMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return r?.value;
  }

  @override
  Future<void> putMeta(String key, String value) async {
    await db
        .into(db.appMeta)
        .insertOnConflictUpdate(
          AppMetaCompanion.insert(key: key, value: value),
        );
    _wrote('putMeta');
  }
}
