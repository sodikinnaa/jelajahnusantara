import 'dart:io';

import 'package:eduquest/data/db/app_database.dart';
import 'package:eduquest/data/repositories/drift_game_store.dart';
import 'package:eduquest/domain/engine/engine_api.dart';
import 'package:eduquest/domain/lives/lives_engine.dart';
import 'package:eduquest/domain/ports/game_store.dart';
import 'package:eduquest/domain/streak/streak_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/test_database.dart';

final _t = DateTime(2026, 10, 2, 9, 30, 15, 123);

PlayerRecord _player({int xp = 0, int coins = 50}) => PlayerRecord(
  nickname: 'Budi',
  avatarId: 'avatar_bima',
  totalXp: xp,
  coins: coins,
  totalCorrectAnswers: 0,
  dailyChallengesCompleted: 0,
  onboardedAt: _t,
  createdAt: _t,
  updatedAt: _t,
);

LedgerEntry _ledger(String key, {int xp = 10, int coins = 5}) => LedgerEntry(
  transactionId: 'tx-$key',
  idempotencyKey: key,
  sourceType: 'test',
  sourceId: 's',
  xpAmount: xp,
  coinAmount: coins,
  createdAt: _t,
);

SessionRecord _session(String id) => SessionRecord(
  sessionId: id,
  kind: SessionKind.level,
  levelId: 'lv_1',
  dateKey: '2026-10-02',
  questionIds: const ['q_1', 'q_2'],
  optionOrder: const {
    'q_1': ['b', 'a'],
    'q_2': ['t', 'f'],
  },
  status: SessionStatus.inProgress,
  startedAt: _t,
  contentVersion: 1,
);

void main() {
  late AppDatabase db;
  late DriftGameStore store;

  setUp(() {
    db = openMemoryDb();
    store = DriftGameStore(db);
  });
  tearDown(() => db.close());

  test('schema v1 with foreign keys enabled', () async {
    expect(db.schemaVersion, 1);
    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fk.data.values.first, 1);
  });

  test('records round-trip with millisecond timestamps', () async {
    await store.transaction((tx) async {
      await tx.putPlayer(_player(xp: 120));
      await tx.putLevelProgress(
        LevelProgressRecord(
          levelId: 'lv_1',
          bestCorrect: 2,
          totalQuestions: 3,
          stars: 2,
          isUnlocked: true,
          isCompleted: true,
          attempts: 1,
          firstCompletedAt: _t,
          lastPlayedAt: _t,
        ),
      );
      await tx.putLives(
        LivesState(current: 3, regenAnchor: _t, lastKnownWallClock: _t),
      );
      await tx.putStreak(
        const StreakState(
          current: 2,
          longest: 4,
          lastDateKey: '2026-10-02',
          runStartDateKey: '2026-10-01',
        ),
      );
      await tx.putSession(_session('s1'));
      await tx.putMeta('k', 'v');
    });
    await store.transaction((tx) async {
      expect((await tx.getPlayer())!.totalXp, 120);
      final lp = (await tx.getLevelProgress('lv_1'))!;
      expect(lp.stars, 2);
      expect(lp.firstCompletedAt, _t);
      final lives = (await tx.getLives())!;
      expect(lives.current, 3);
      expect(lives.regenAnchor, _t);
      expect(lives.lastKnownWallClock, _t);
      final st = (await tx.getStreak())!;
      expect([st.current, st.longest], [2, 4]);
      expect(st.runStartDateKey, '2026-10-01');
      final s = (await tx.getSession('s1'))!;
      expect(s.optionOrder['q_1'], ['b', 'a']);
      expect(s.questionIds, ['q_1', 'q_2']);
      expect(s.status, SessionStatus.inProgress);
      expect(await tx.getMeta('k'), 'v');
    });
  });

  test('answers are unique per (session, question)', () async {
    await store.transaction((tx) => tx.putSession(_session('s1')));
    final a = AnswerRecord(
      sessionId: 's1',
      questionId: 'q_1',
      selectedOptionId: 'b',
      isCorrect: true,
      livesLost: 0,
      outOfLives: false,
      answeredAt: _t,
    );
    expect(await store.transaction((tx) => tx.insertAnswer(a)), isTrue);
    expect(await store.transaction((tx) => tx.insertAnswer(a)), isFalse);
    final answers = await store.transaction((tx) => tx.answersFor('s1'));
    expect(answers, hasLength(1));
  });

  test('answer for unknown session violates foreign key', () async {
    final a = AnswerRecord(
      sessionId: 'nope',
      questionId: 'q_1',
      selectedOptionId: 'b',
      isCorrect: true,
      livesLost: 0,
      outOfLives: false,
      answeredAt: _t,
    );
    await expectLater(
      store.transaction((tx) => tx.insertAnswer(a)),
      throwsA(anything),
    );
  });

  test('ledger idempotency key is UNIQUE', () async {
    await store.transaction((tx) => tx.insertLedger(_ledger('k1')));
    await expectLater(
      store.transaction(
        (tx) => tx.insertLedger(
          LedgerEntry(
            transactionId: 'other',
            idempotencyKey: 'k1',
            sourceType: 't',
            sourceId: 's',
            xpAmount: 1,
            coinAmount: 1,
            createdAt: _t,
          ),
        ),
      ),
      throwsA(anything),
    );
    final all = await store.transaction((tx) => tx.allLedger());
    expect(all, hasLength(1));
  });

  test('throwing inside transaction rolls back all writes', () async {
    await store.transaction((tx) => tx.putPlayer(_player(coins: 50)));
    await expectLater(
      store.transaction((tx) async {
        await tx.insertLedger(_ledger('k2'));
        await tx.putPlayer(_player(coins: 999));
        throw StateError('boom');
      }),
      throwsStateError,
    );
    await store.transaction((tx) async {
      expect((await tx.getPlayer())!.coins, 50);
      expect(await tx.ledgerByKey('k2'), isNull);
    });
  });

  test('fault hook fires after a write and rolls back', () async {
    final faulty = DriftGameStore(
      db,
      debugFaultHook: (op) {
        if (op == 'insertLedger') throw StateError('injected');
      },
    );
    await expectLater(
      faulty.transaction((tx) => tx.insertLedger(_ledger('k3'))),
      throwsStateError,
    );
    expect(await store.transaction((tx) => tx.ledgerByKey('k3')), isNull);
  });

  test('resetAll wipes every table', () async {
    await store.transaction((tx) async {
      await tx.putPlayer(_player());
      await tx.insertLedger(_ledger('k'));
      await tx.putSession(_session('s1'));
      await tx.insertAnswer(
        AnswerRecord(
          sessionId: 's1',
          questionId: 'q_1',
          selectedOptionId: 'a',
          isCorrect: false,
          livesLost: 1,
          outOfLives: false,
          answeredAt: _t,
        ),
      );
      await tx.putAchievement(
        AchievementRecord(achievementId: 'a', claimed: true, claimedAt: _t),
      );
      await tx.putDaily(
        const DailyChallengeRecord(
          dateKey: '2026-10-02',
          sessionId: 's1',
          seed: 1,
          totalQuestions: 2,
          score: 1,
          isCompleted: true,
          rewardClaimed: true,
        ),
      );
    });
    await store.resetAll();
    await store.transaction((tx) async {
      expect(await tx.getPlayer(), isNull);
      expect(await tx.allLedger(), isEmpty);
      expect(await tx.getSession('s1'), isNull);
      expect(await tx.allAchievements(), isEmpty);
      expect(await tx.getDaily('2026-10-02'), isNull);
    });
  });

  test('file database persists across close/reopen', () async {
    final dir = createTempDbDir();
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/game.sqlite');

    var fdb = openFileDb(file);
    await DriftGameStore(fdb).transaction((tx) async {
      await tx.putPlayer(_player(xp: 77, coins: 33));
      await tx.insertLedger(_ledger('persist'));
    });
    final mode = await fdb.customSelect('PRAGMA journal_mode').getSingle();
    expect(mode.data.values.first.toString().toLowerCase(), 'wal');
    await fdb.close();

    fdb = openFileDb(file);
    await DriftGameStore(fdb).transaction((tx) async {
      final p = (await tx.getPlayer())!;
      expect([p.totalXp, p.coins], [77, 33]);
      expect(await tx.ledgerByKey('persist'), isNotNull);
    });
    await fdb.close();
  });
}
