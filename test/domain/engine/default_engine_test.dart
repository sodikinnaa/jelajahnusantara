import 'package:eduquest/data/content/content_pack_loader.dart';
import 'package:eduquest/data/repositories/drift_game_store.dart';
import 'package:eduquest/domain/engine/engine_api.dart';
import 'package:eduquest/domain/models/content.dart';
import 'package:eduquest/domain/ports/game_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/engine_harness.dart';
import '../../fixtures/fixture_pack.dart';

void main() {
  late EngineHarness h;
  EduQuestEngine e() => h.engine;

  tearDown(() => h.dispose());

  group('onboarding & profile', () {
    setUp(() async => h = await EngineHarness.create());

    test('hasPlayer false until onboarding; starting coins granted', () async {
      expect(await e().hasPlayer(), isFalse);
      await e().completeOnboarding(nickname: '  Budi   S ', avatarId: 'x');
      expect(await e().hasPlayer(), isTrue);
      final p = (await e().loadProfile()).profile;
      expect(p.nickname, 'Budi S');
      expect(p.avatarId, 'avatar_bima'); // invalid avatar => first
      expect(p.coins, 50);
      expect(p.totalXp, 0);
    });

    test('empty nickname => policy default; invalid throws', () async {
      await expectLater(
        e().completeOnboarding(nickname: 'a!', avatarId: 'avatar_garuda'),
        throwsA(isA<NicknameInvalid>()),
      );
      expect(await e().hasPlayer(), isFalse);
      await e().completeOnboarding(nickname: '', avatarId: 'avatar_garuda');
      final p = (await e().loadProfile()).profile;
      expect(p.nickname, 'Petualang Nusantara');
      expect(p.avatarId, 'avatar_garuda');
      await e().updateProfile(nickname: 'Sri Ayu', avatarId: 'avatar_srikandi');
      final p2 = (await e().loadProfile()).profile;
      expect([p2.nickname, p2.avatarId], ['Sri Ayu', 'avatar_srikandi']);
      expect(p2.coins, 50, reason: 'profile update must not re-grant coins');
    });
  });

  group('level completion', () {
    setUp(() async {
      h = await EngineHarness.create();
      await h.onboard();
    });

    test('first clear: rewards, unlock, ledger, streak', () async {
      expect((await e().loadLevel('lv_2')).status, LevelStatus.locked);
      final s = await h.startLevel('lv_1');
      // Session persisted BEFORE answering.
      expect(await e().loadSession(s.sessionId), isNotNull);
      await h.answer(s, correct: 3);
      final r = await e().completeSession(s.sessionId);

      expect(r.passed, isTrue);
      expect(r.stars, 3);
      expect(r.isReplay, isFalse);
      expect(r.alreadyApplied, isFalse);
      expect(r.totalXp, 30 + 20 + 20);
      expect(r.totalCoins, 10 + 10);
      expect(r.nextLevelId, 'lv_2');
      expect(r.nextLevelUnlocked, isTrue);
      expect(r.streak.current, 1);
      expect(
        r.newlyClaimableAchievements.map((a) => a.def.id),
        unorderedEquals(['ach_first_level', 'ach_perfect']),
      );

      final p = (await e().loadProfile()).profile;
      expect([p.totalXp, p.coins], [70, 70]);
      expect((await e().loadLevel('lv_1')).status, LevelStatus.completed);
      expect((await e().loadLevel('lv_2')).status, LevelStatus.unlocked);
      final ledger = await h.ledger();
      expect(
        ledger.single.idempotencyKey,
        'mini_history:${s.sessionId}:level_completion',
      );
      expect([ledger.single.xpAmount, ledger.single.coinAmount], [70, 20]);
    });

    test('double complete with same session id is idempotent', () async {
      final s = await h.startLevel('lv_1');
      await h.answer(s, correct: 3);
      final r1 = await e().completeSession(s.sessionId);
      final r2 = await e().completeSession(s.sessionId);
      expect(r2.alreadyApplied, isTrue);
      expect(r2.totalXp, r1.totalXp);
      expect(r2.totalCoins, r1.totalCoins);
      expect(r2.stars, r1.stars);
      expect(r2.lines.length, r1.lines.length);
      final p = (await e().loadProfile()).profile;
      expect([p.totalXp, p.coins], [70, 70]);
      expect(await h.ledger(), hasLength(1));
    });

    test('replay uses replay policy and a new session id', () async {
      final r1 = await h.playLevel('lv_1', correct: 3);
      final r2 = await h.playLevel('lv_1', correct: 3);
      expect(r2.sessionId, isNot(r1.sessionId));
      expect(r2.isReplay, isTrue);
      expect(r2.totalXp, 6 + 4 + 4);
      expect(r2.totalCoins, 0);
      final p = (await e().loadProfile()).profile;
      expect([p.totalXp, p.coins], [84, 70]);
    });

    test('failing attempt: no unlock, no coins, only per-correct XP', () async {
      final r = await h.playLevel('lv_1', correct: 1);
      expect(r.passed, isFalse);
      expect(r.totalCoins, 0);
      expect(r.totalXp, 10);
      expect(r.nextLevelUnlocked, isFalse);
      expect((await e().loadLevel('lv_2')).status, LevelStatus.locked);
      expect((await e().loadLevel('lv_1')).status, LevelStatus.unlocked);
      expect((await e().loadProfile()).profile.coins, 50);
      expect(r.streak.current, 0, reason: 'only passed levels count');
    });

    test('stars are non-regressive', () async {
      await h.playLevel('lv_1', correct: 3);
      await h.playLevel('lv_1', correct: 2);
      expect((await e().loadLevel('lv_1')).stars, 3);
    });

    test('incomplete session cannot be completed', () async {
      final s = await h.startLevel('lv_1');
      await expectLater(e().completeSession(s.sessionId), throwsStateError);
      await expectLater(e().completeSession('nope'), throwsStateError);
    });

    test(
      'locked and blocked levels cannot start; lesson always loads',
      () async {
        final locked = await e().startLevelQuiz('lv_3');
        expect(locked, isA<QuizBlockedLocked>());
        expect((locked as QuizBlockedLocked).requiredLevelTitle, 'Level Dua');
        expect((await e().loadLesson('lv_3')).lesson.id, 'ls_3');
        await expectLater(e().loadLesson('ghost'), throwsStateError);
      },
    );

    test('options shuffle deterministically per session and persist', () async {
      final s = await h.startLevel('lv_1');
      final again = (await e().loadSession(s.sessionId))!;
      for (var i = 0; i < s.questions.length; i++) {
        expect(
          again.questions[i].options.map((o) => o.id),
          s.questions[i].options.map((o) => o.id),
        );
        expect(
          s.questions[i].options.map((o) => o.id).toSet(),
          h.content.pack.levels.first.questionIds.isNotEmpty
              ? (h.content.pack.questions[s.questions[i].id]! as ChoiceQuestion)
                    .options
                    .map((o) => o.id)
                    .toSet()
              : null,
        );
      }
      final q = s.questions.first;
      final fb = await e().submitAnswer(
        sessionId: s.sessionId,
        questionId: q.id,
        optionId: q.correctOptionId,
      );
      expect(fb.isCorrect, isTrue);
      expect((await e().loadSession(s.sessionId))!.answered.keys, [q.id]);
    });

    test('starting a new session abandons the stale one', () async {
      final s1 = await h.startLevel('lv_1');
      final s2 = await h.startLevel('lv_1');
      expect(s2.sessionId, isNot(s1.sessionId));
      final stale = await h.store.transaction(
        (tx) => tx.getSession(s1.sessionId),
      );
      expect(stale!.status, SessionStatus.abandoned);
    });
  });

  group('transaction rollback', () {
    test('failure after ledger insert leaves no partial state', () async {
      var armed = false;
      h = await EngineHarness.create(
        fault: (op) {
          if (armed && op == 'insertLedger') {
            throw StateError('simulated crash');
          }
        },
      );
      await h.onboard();
      final s = await h.startLevel('lv_1');
      await h.answer(s, correct: 3);
      armed = true;
      await expectLater(e().completeSession(s.sessionId), throwsStateError);

      expect(await h.ledger(), isEmpty);
      final p = (await h.player())!;
      expect([p.totalXp, p.coins], [0, 50]);
      expect((await e().loadLevel('lv_1')).status, LevelStatus.unlocked);
      expect((await e().loadLevel('lv_2')).status, LevelStatus.locked);
      final session = await h.store.transaction(
        (tx) => tx.getSession(s.sessionId),
      );
      expect(session!.status, SessionStatus.inProgress);
      expect(session.resultJson, isNull);

      // Retry once the fault is gone succeeds exactly once.
      armed = false;
      final r = await e().completeSession(s.sessionId);
      expect(r.alreadyApplied, isFalse);
      expect((await h.player())!.coins, 70);
    });
  });

  group('persistence across restart (file DB)', () {
    setUp(() async {
      h = await EngineHarness.create(fileBacked: true);
      await h.onboard();
    });

    test('retry after reopen is still idempotent with same result', () async {
      final s = await h.startLevel('lv_1');
      await h.answer(s, correct: 3);
      final r1 = await e().completeSession(s.sessionId);
      await h.restart();
      final r2 = await e().completeSession(s.sessionId);
      expect(r2.alreadyApplied, isTrue);
      expect(r2.totalXp, r1.totalXp);
      expect(r2.totalCoins, r1.totalCoins);
      expect(r2.lines.map((l) => l.label), r1.lines.map((l) => l.label));
      expect(r2.playerLevelAfter.totalXp, r1.playerLevelAfter.totalXp);
      expect(
        r2.newlyClaimableAchievements.length,
        r1.newlyClaimableAchievements.length,
      );
      expect(await h.ledger(), hasLength(1));
    });

    test('XP, coins and unlocks survive restart', () async {
      await h.playLevel('lv_1', correct: 3);
      await h.restart();
      expect(await e().hasPlayer(), isTrue);
      final home = await e().loadHome();
      expect(home.profile.totalXp, 70);
      expect(home.profile.coins, 70);
      expect(home.continueLevel!.level.id, 'lv_2');
      expect((await e().loadLevel('lv_1')).stars, 3);
    });

    test('in-progress session resumes after restart with same order', () async {
      final s = await h.startLevel('lv_1');
      await e().submitAnswer(
        sessionId: s.sessionId,
        questionId: s.questions.first.id,
        optionId: EngineHarness.wrongOption(s.questions.first),
      );
      await h.restart();
      final again = (await e().loadSession(s.sessionId))!;
      expect(again.answered, hasLength(1));
      expect(
        again.questions.first.options.map((o) => o.id),
        s.questions.first.options.map((o) => o.id),
      );
      expect((await e().loadLives()).current, 4);
    });
  });

  group('lives', () {
    setUp(() async {
      h = await EngineHarness.create();
      await h.onboard();
    });

    test('duplicate wrong submit does not double-decrement', () async {
      final s = await h.startLevel('lv_1');
      final q = s.questions.first;
      final wrong = EngineHarness.wrongOption(q);
      final f1 = await e().submitAnswer(
        sessionId: s.sessionId,
        questionId: q.id,
        optionId: wrong,
      );
      final f2 = await e().submitAnswer(
        sessionId: s.sessionId,
        questionId: q.id,
        optionId: q.correctOptionId, // changing the answer is ignored
      );
      expect(f1.livesLost, 1);
      expect(f2.isCorrect, isFalse);
      expect(f2.selectedOptionId, wrong);
      expect(f2.livesLost, 1);
      expect((await e().loadLives()).current, 4);
    });

    test(
      'losing the last life on the FINAL question still scores the attempt',
      () async {
        await h.playLevel('lv_1', correct: 0); // 5 -> 2
        await h.playLevel('lv_1', correct: 2); // last wrong: 2 -> 1
        final s = await h.startLevel('lv_1');
        final fbs = await h.answer(s, correct: 2); // last wrong: 1 -> 0
        expect(fbs, hasLength(3));
        expect(fbs.last.livesAfter.current, 0);
        expect(fbs.last.outOfLives, isFalse);
        final r = await e().completeSession(s.sessionId);
        expect(r.correct, 2);
        expect(r.total, 3);
        expect(r.alreadyApplied, isFalse);
      },
    );

    test(
      'out of lives ends session; start blocked, lesson still works',
      () async {
        await h.playLevel('lv_1', correct: 0); // 5 -> 2
        final s = await h.startLevel('lv_1');
        final fbs = await h.answer(s, correct: 0);
        expect(fbs, hasLength(2));
        expect(fbs.last.outOfLives, isTrue);
        expect(fbs.last.livesAfter.current, 0);
        await expectLater(e().completeSession(s.sessionId), throwsStateError);

        final blocked = await e().startLevelQuiz('lv_1');
        expect(blocked, isA<QuizBlockedNoLives>());
        expect((blocked as QuizBlockedNoLives).lives.secondsToNextLife, 1200);
        final lesson = await e().loadLesson('lv_1');
        expect(lesson.lesson.id, 'ls_1');
        expect(lesson.lives.current, 0);
      },
    );

    test('regen 40 min at 20-min interval adds 2, capped at max', () async {
      await h.playLevel('lv_1', correct: 0); // 5 -> 2
      h.clock.advance(const Duration(minutes: 40));
      expect((await e().loadLives()).current, 4);
      h.clock.advance(const Duration(hours: 3));
      final l = await e().loadLives();
      expect(l.current, 5);
      expect(l.secondsToNextLife, isNull);
    });

    test('clock rollback freezes regeneration', () async {
      final s = await h.startLevel('lv_1');
      await e().submitAnswer(
        sessionId: s.sessionId,
        questionId: s.questions.first.id,
        optionId: EngineHarness.wrongOption(s.questions.first),
      );
      final t = h.clock.now();
      h.clock.set(t.subtract(const Duration(hours: 2)));
      final back = await e().loadLives();
      expect(back.current, 4);
      expect(back.clockRollbackDetected, isTrue);
      expect(back.secondsToNextLife, isNull);
      h.clock.set(t.add(const Duration(minutes: 20)));
      final fwd = await e().loadLives();
      expect(fwd.current, 5);
      expect(fwd.clockRollbackDetected, isFalse);
    });

    test('refill with coins is atomic; insufficient coins rejected', () async {
      expect(await e().refillLivesWithCoins(), isA<RefillNotAvailable>());
      await h.playLevel('lv_1', correct: 0); // lives 2, coins 50
      final ok = await e().refillLivesWithCoins();
      expect(ok, isA<RefillSucceeded>());
      expect((ok as RefillSucceeded).lives.current, 5);
      expect((await e().loadProfile()).profile.coins, 0);
      final refill = (await h.ledger()).where(
        (l) => l.sourceType == 'lives_refill',
      );
      expect(refill.single.coinAmount, -50);

      await h.playLevel('lv_1', correct: 0); // lives 2, coins 0
      expect(await e().refillLivesWithCoins(), isA<RefillInsufficientCoins>());
      expect((await e().loadLives()).current, 2);
      expect((await e().loadProfile()).profile.coins, 0);
      expect((await e().loadLives()).canAffordRefill, isFalse);
    });
  });

  group('lives disabled config', () {
    test('never decrements, never blocks', () async {
      final pack = FixturePack.miniHistory();
      pack.features['livesEnabled'] = false;
      h = await EngineHarness.create(pack: pack);
      await h.onboard();
      for (var i = 0; i < 3; i++) {
        final fbs = await h.answer(await h.startLevel('lv_1'), correct: 0);
        expect(fbs.every((f) => f.livesLost == 0 && !f.outOfLives), isTrue);
      }
      final lives = await e().loadLives();
      expect(lives.enabled, isFalse);
      expect(await e().startLevelQuiz('lv_1'), isA<QuizStarted>());
      expect(await e().refillLivesWithCoins(), isA<RefillNotAvailable>());
    });
  });

  group('pass threshold policy', () {
    test('70% requires 3/3 while 2/3 passes with 2', () async {
      final pack = FixturePack.miniHistory();
      pack.policy['pass'] = {
        'minRatio': {'numerator': 70, 'denominator': 100},
      };
      h = await EngineHarness.create(pack: pack);
      await h.onboard();
      final r = await h.playLevel('lv_1', correct: 2);
      expect(r.passed, isFalse);
      expect((await e().loadLevel('lv_2')).status, LevelStatus.locked);
      await h.dispose();

      h = await EngineHarness.create();
      await h.onboard();
      final r2 = await h.playLevel('lv_1', correct: 2);
      expect(r2.passed, isTrue);
      expect((await e().loadLevel('lv_2')).status, LevelStatus.unlocked);
    });
  });

  group('streak', () {
    setUp(() async {
      h = await EngineHarness.create(now: DateTime(2026, 10, 1, 9));
      await h.onboard();
    });

    test(
      'same day no double, next day +1, gap resets keeping longest',
      () async {
        expect((await h.playLevel('lv_1', correct: 3)).streak.current, 1);
        expect((await h.playLevel('lv_1', correct: 3)).streak.current, 1);
        h.clock.advance(const Duration(days: 1));
        expect((await h.playLevel('lv_1', correct: 3)).streak.current, 2);
        h.clock.advance(const Duration(days: 3));
        expect((await e().loadHome()).streak.current, 0);
        final r = await h.playLevel('lv_1', correct: 3);
        expect(r.streak.current, 1);
        expect(r.streak.longest, 2);
        expect((await e().loadProfile()).longestStreak, 2);
      },
    );

    test('milestone granted once per streak run', () async {
      await h.playLevel('lv_1', correct: 3);
      h.clock.advance(const Duration(days: 1));
      await h.playLevel('lv_1', correct: 3);
      h.clock.advance(const Duration(days: 1));
      final r3 = await h.playLevel('lv_1', correct: 3);
      expect(r3.lines.map((l) => l.label), contains('Streak 3 hari'));
      final again = await h.playLevel('lv_1', correct: 3);
      expect(again.lines.map((l) => l.label), isNot(contains('Streak 3 hari')));
      final keys = (await h.ledger())
          .where((l) => l.sourceType == 'streak_milestone')
          .map((l) => l.idempotencyKey);
      expect(keys, ['mini_history:streak:2026-10-01:3']);
    });

    test(
      'level started 23:59 and completed 00:01 counts for new day',
      () async {
        h.clock.set(DateTime(2026, 10, 1, 23, 59));
        final s = await h.startLevel('lv_1');
        await h.answer(s, correct: 3);
        h.clock.set(DateTime(2026, 10, 2, 0, 1));
        final r = await e().completeSession(s.sessionId);
        expect(r.streak.completedToday, isTrue);
        final st = await h.store.transaction((tx) => tx.getStreak());
        expect(st!.lastDateKey, '2026-10-02');
      },
    );
  });

  group('daily challenge', () {
    setUp(() async {
      h = await EngineHarness.create(now: DateTime(2026, 10, 2, 10));
      await h.onboard();
    });

    Future<QuizSessionView> startDaily() async {
      final r = await e().startDailyChallenge();
      if (r is! QuizStarted) throw StateError('daily not started: $r');
      return r.session;
    }

    test('deterministic for a date, different next date', () async {
      final a = await startDaily();
      final b = await startDaily(); // stale a is abandoned, same picks
      expect(b.questions.map((q) => q.id), a.questions.map((q) => q.id));
      expect(a.questions, hasLength(5));
      expect(a.dateKey, '2026-10-02');
      h.clock.advance(const Duration(days: 1));
      final c = await startDaily();
      expect(
        c.questions.map((q) => q.id),
        isNot(equals(a.questions.map((q) => q.id))),
      );
    });

    test('single reward per date, no lives consumed', () async {
      final s = await startDaily();
      final fbs = await h.answer(s, correct: 0);
      expect(fbs.every((f) => f.livesLost == 0), isTrue);
      expect((await e().loadLives()).current, 5);
      final r = await e().completeSession(s.sessionId);
      expect(r.kind, SessionKind.dailyChallenge);
      expect([r.totalXp, r.totalCoins], [100, 50]);
      expect(await e().startDailyChallenge(), isA<QuizBlockedDailyDone>());
      final again = await e().completeSession(s.sessionId);
      expect(again.alreadyApplied, isTrue);
      final daily = (await h.ledger()).where(
        (l) => l.sourceType == 'daily_challenge',
      );
      expect(
        daily.single.idempotencyKey,
        'mini_history:daily_challenge:2026-10-02',
      );
      final status = await e().loadDailyChallenge();
      expect(status.completedToday, isTrue);
      expect(status.secondsUntilReset, 14 * 3600);
    });

    test('reward uses the start dateKey across midnight', () async {
      h.clock.set(DateTime(2026, 10, 2, 23, 59));
      final s = await startDaily();
      await h.answer(s, correct: 5);
      h.clock.set(DateTime(2026, 10, 3, 0, 1));
      await e().completeSession(s.sessionId);
      final key = (await h.ledger())
          .singleWhere((l) => l.sourceType == 'daily_challenge')
          .idempotencyKey;
      expect(key, 'mini_history:daily_challenge:2026-10-02');
      final today = await e().loadDailyChallenge();
      expect(today.dateKey, '2026-10-03');
      expect(today.completedToday, isFalse);
      expect(await e().startDailyChallenge(), isA<QuizStarted>());
    });

    test('disabled feature blocks start', () async {
      await h.dispose();
      final pack = FixturePack.miniHistory();
      pack.features['dailyChallengeEnabled'] = false;
      h = await EngineHarness.create(pack: pack);
      expect(
        await e().startDailyChallenge(),
        isA<QuizBlockedFeatureDisabled>(),
      );
      expect((await e().loadDailyChallenge()).enabled, isFalse);
    });
  });

  group('achievements', () {
    setUp(() async {
      h = await EngineHarness.create();
      await h.onboard();
    });

    test('progress, single claim, ledger has one row', () async {
      var list = await e().loadAchievements();
      expect(list.every((a) => a.state == AchievementState.inProgress), isTrue);
      expect(
        await e().claimAchievement('ach_first_level'),
        isA<ClaimNotEligible>(),
      );

      await h.playLevel('lv_1', correct: 3);
      list = await e().loadAchievements();
      final first = list.firstWhere((a) => a.def.id == 'ach_first_level');
      expect(first.state, AchievementState.claimable);
      final correct = list.firstWhere((a) => a.def.id == 'ach_correct_5');
      expect(
        [correct.current, correct.state.index],
        [3, AchievementState.inProgress.index],
      );
      expect((await e().loadHome()).claimableAchievements, 2);

      final c1 = await e().claimAchievement('ach_first_level');
      expect(c1, isA<ClaimSucceeded>());
      expect((c1 as ClaimSucceeded).coins, 10);
      expect(
        await e().claimAchievement('ach_first_level'),
        isA<ClaimAlreadyClaimed>(),
      );
      final rows = (await h.ledger()).where(
        (l) => l.idempotencyKey == 'mini_history:achievement:ach_first_level',
      );
      expect(rows, hasLength(1));
      expect((await e().loadProfile()).profile.coins, 70 + 10);
      final after = await e().loadAchievements();
      expect(
        after.firstWhere((a) => a.def.id == 'ach_first_level').state,
        AchievementState.claimed,
      );
    });
  });

  group('content updates', () {
    test('inserting a level & bumping version keeps progress by id', () async {
      h = await EngineHarness.create(fileBacked: true);
      await h.onboard();
      await h.playLevel('lv_1', correct: 3);

      final v2 = FixturePack.miniHistory();
      v2.config['contentVersion'] = 2;
      v2.levels.insert(1, {
        'id': 'lv_1b',
        'chapterId': 'ch_1',
        'order': 2,
        'title': 'Level Sisipan',
        'description': '',
        'lessonId': 'ls_1',
        'questionIds': ['q_1', 'q_3'],
        'coinReward': 0,
        'unlockRequirement': 'lv_1',
      });
      v2.level('lv_2')['order'] = 3;
      v2.level('lv_2')['unlockRequirement'] = 'lv_1b';
      v2.level('lv_3')['order'] = 4;
      final loaded = await v2.load(strict: true);
      await h.restart(withContent: loaded);

      expect(e().content.contentVersion, 2);
      final lv1 = await e().loadLevel('lv_1');
      expect(lv1.status, LevelStatus.completed);
      expect(lv1.stars, 3);
      expect((await e().loadLevel('lv_1b')).status, LevelStatus.unlocked);
      // lv_2 was unlocked under v1; unlock is never revoked.
      expect((await e().loadLevel('lv_2')).status, LevelStatus.unlocked);
      expect((await e().loadProfile()).profile.totalXp, 70);
      final chapters = await e().loadChapters();
      expect(chapters.single.levels.map((n) => n.level.id), [
        'lv_1',
        'lv_1b',
        'lv_2',
        'lv_3',
      ]);
      expect(chapters.single.completedCount, 1);
    });
  });

  group('home, chapters, blocked content, reset', () {
    test('blocked level is listed with block and cannot start', () async {
      final pack = FixturePack.miniHistory();
      pack.question('q_2')['type'] = 'drag_and_drop';
      h = await EngineHarness.create(pack: pack);
      await h.onboard();
      final node = await e().loadLevel('lv_1');
      expect(node.block!.code, 'unsupported_question_type');
      final r = await e().startLevelQuiz('lv_1');
      expect(r, isA<QuizBlockedContent>());
      expect((await e().loadLesson('lv_1')).levelBlock, isNotNull);
      final chapter = await e().loadChapter('ch_1');
      expect(chapter.levels, hasLength(3));
      expect(e().contentInfo().issues, isNotEmpty);
    });

    test('home summary and reset wipe everything', () async {
      h = await EngineHarness.create();
      await h.onboard();
      var home = await e().loadHome();
      expect(home.appName, 'Mini Sejarah (fixture)');
      expect(home.currencyName, 'Koin');
      expect(home.continueLevel!.level.id, 'lv_1');
      expect(home.allLevelsCompleted, isFalse);
      expect(home.dailyChallengeAvailable, isTrue);
      expect(home.policyIsProvisional, isTrue);
      expect(home.lives.current, 5);
      await h.playLevel('lv_1', correct: 3);
      await h.playLevel('lv_2', correct: 3);
      await h.playLevel('lv_3', correct: 3);
      home = await e().loadHome();
      expect(home.allLevelsCompleted, isTrue);
      expect(home.continueLevel, isNull);
      expect(home.overallProgress, 1.0);
      final profile = await e().loadProfile();
      expect(profile.levelsCompleted, 3);
      expect(profile.totalStars, 9);
      expect(profile.availableAvatarIds, hasLength(3));

      await e().resetProgress();
      expect(await e().hasPlayer(), isFalse);
      expect(await h.ledger(), isEmpty);
      expect((await e().loadLevel('lv_2')).status, LevelStatus.locked);
      expect((await e().loadLives()).current, 5);
    });

    test('contentInfo reports versions and review status', () async {
      h = await EngineHarness.create();
      final info = e().contentInfo();
      expect(info.engineVersion, '1.0.0');
      expect(info.contentPackId, 'mini_history');
      expect(info.review.status, 'needs_human_review');
      expect(info.policyStatus, 'provisional_demo');
    });
  });

  test('DriftGameStore is the GameStore port implementation', () async {
    h = await EngineHarness.create();
    expect(h.store, isA<GameStore>());
    expect(h.store, isA<DriftGameStore>());
    expect(h.content, isA<LoadedContent>());
  });
}
