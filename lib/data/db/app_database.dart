// Drift (SQLite) schema for local progress. Source of truth for progress,
// rewards and sessions (not SharedPreferences).
//
// Timestamps are stored as INTEGER epoch milliseconds (exact, zone-free).
//
// MIGRATION POLICY (schemaVersion 1):
// - onUpgrade is ADDITIVE ONLY: new tables / new nullable-or-defaulted
//   columns. Never drop or rename columns holding player progress, never
//   rewrite level ids. Progress is keyed by stable content ids, so content
//   updates (contentVersion bumps) need no DB migration at all.
// - Each future version adds a `if (from < N) { ... }` step below.
import 'package:drift/drift.dart';

import 'connection/connection.dart';

part 'app_database.g.dart';

@DataClassName('DbPlayerProgress')
class PlayerProgress extends Table {
  TextColumn get id => text()();
  TextColumn get nickname => text()();
  TextColumn get avatarId => text()();
  IntColumn get totalXp => integer().withDefault(const Constant(0))();
  IntColumn get coins => integer().withDefault(const Constant(0))();
  IntColumn get totalCorrectAnswers =>
      integer().withDefault(const Constant(0))();
  IntColumn get dailyChallengesCompleted =>
      integer().withDefault(const Constant(0))();
  IntColumn get onboardedAt => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('DbLevelProgress')
class LevelProgress extends Table {
  TextColumn get levelId => text()();
  IntColumn get bestCorrect => integer().withDefault(const Constant(0))();
  IntColumn get totalQuestions => integer().withDefault(const Constant(0))();
  IntColumn get stars => integer().withDefault(const Constant(0))();
  BoolColumn get isUnlocked => boolean().withDefault(const Constant(false))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get firstCompletedAt => integer().nullable()();
  IntColumn get lastPlayedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {levelId};
}

@DataClassName('DbRewardLedger')
class RewardLedger extends Table {
  TextColumn get transactionId => text()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get sourceType => text()();
  TextColumn get sourceId => text()();
  IntColumn get xpAmount => integer()();
  IntColumn get coinAmount => integer()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {transactionId};
}

@DataClassName('DbQuizSession')
class QuizSessions extends Table {
  TextColumn get sessionId => text()();
  TextColumn get kind => text()(); // level | daily_challenge
  TextColumn get levelId => text().nullable()();
  TextColumn get dateKey => text().nullable()();
  TextColumn get questionIds => text()(); // JSON array
  TextColumn get optionOrder => text()(); // JSON {questionId: [optionId]}
  TextColumn get status => text()(); // in_progress | completed | abandoned
  IntColumn get startedAt => integer()();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get contentVersion => integer()();
  TextColumn get resultJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {sessionId};
}

@DataClassName('DbSessionAnswer')
class SessionAnswers extends Table {
  TextColumn get sessionId => text().references(
    QuizSessions,
    #sessionId,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get questionId => text()();
  TextColumn get selectedOptionId => text()();
  BoolColumn get isCorrect => boolean()();
  IntColumn get livesLost => integer().withDefault(const Constant(0))();
  BoolColumn get outOfLives => boolean().withDefault(const Constant(false))();
  IntColumn get answeredAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {sessionId, questionId};
}

@DataClassName('DbLivesTimer')
class LivesTimer extends Table {
  TextColumn get id => text()();
  IntColumn get currentLives => integer()();
  IntColumn get regenAnchorAt => integer().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('DbStreakRecord')
class StreakRecord extends Table {
  TextColumn get id => text()();
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();
  IntColumn get longestStreak => integer().withDefault(const Constant(0))();
  TextColumn get lastCompletedDate => text().nullable()();
  TextColumn get runStartDate => text().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('DbAchievementProgress')
class AchievementProgress extends Table {
  TextColumn get achievementId => text()();
  BoolColumn get claimed => boolean().withDefault(const Constant(false))();
  IntColumn get claimedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {achievementId};
}

@DataClassName('DbDailyChallengeRecord')
class DailyChallengeRecordTable extends Table {
  @override
  String get tableName => 'daily_challenge_record';

  TextColumn get dateKey => text()();
  TextColumn get sessionId => text().nullable()();
  IntColumn get seed => integer()();
  IntColumn get totalQuestions => integer()();
  IntColumn get score => integer().withDefault(const Constant(0))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  BoolColumn get rewardClaimed =>
      boolean().withDefault(const Constant(false))();
  IntColumn get completedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {dateKey};
}

@DataClassName('DbAppMeta')
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    PlayerProgress,
    LevelProgress,
    RewardLedger,
    QuizSessions,
    SessionAnswers,
    LivesTimer,
    StreakRecord,
    AchievementProgress,
    DailyChallengeRecordTable,
    AppMeta,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Platform database: `$name.sqlite` in app documents on native; on web the
  /// drift worker setup with bounded probing + main-thread IndexedDB fallback
  /// (see connection/connection_web.dart and web_open_strategy.dart).
  static AppDatabase openNamed(String name) =>
      AppDatabase(openPlatformExecutor(name));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Additive-only policy (see file header). No steps yet for v1.
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      try {
        // WAL for file databases; in-memory/web backends ignore or reject it.
        await customSelect('PRAGMA journal_mode = WAL').get();
      } catch (_) {}
    },
  );
}
