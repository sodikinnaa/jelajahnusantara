import 'package:eduquest/domain/achievements/achievement_evaluator.dart';
import 'package:eduquest/domain/config/game_config.dart';
import 'package:eduquest/domain/daily/daily_challenge_generator.dart';
import 'package:eduquest/domain/engine/engine_api.dart';
import 'package:eduquest/domain/ids/id_generator.dart';
import 'package:eduquest/domain/lives/lives_engine.dart';
import 'package:eduquest/domain/models/content.dart';
import 'package:eduquest/domain/profile/nickname.dart';
import 'package:eduquest/domain/progression/progression_service.dart';
import 'package:eduquest/domain/quiz/question_types.dart';
import 'package:eduquest/domain/quiz/scoring.dart';
import 'package:eduquest/domain/rewards/reward_calculator.dart';
import 'package:eduquest/domain/streak/streak_engine.dart';
import 'package:eduquest/domain/time/clock.dart';
import 'package:eduquest/domain/util/deterministic_random.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/fixture_pack.dart';

const _review = ReviewInfo(status: 'needs_human_review');

void main() {
  group('ProgressionService', () {
    const svc = ProgressionService(
      ProgressionPolicy(levelXpThresholds: [0, 100, 250, 450]),
    );

    test('maps XP to level, floor and next threshold', () {
      final l1 = svc.infoFor(0);
      expect([l1.level, l1.currentLevelFloorXp, l1.nextLevelXp], [1, 0, 100]);
      final l2 = svc.infoFor(100);
      expect([l2.level, l2.currentLevelFloorXp, l2.nextLevelXp], [2, 100, 250]);
      final l2b = svc.infoFor(249);
      expect(l2b.level, 2);
      expect(l2b.fraction, closeTo(149 / 150, 1e-9));
      final l4 = svc.infoFor(450);
      expect([l4.level, l4.currentLevelFloorXp, l4.nextLevelXp], [4, 450, 650]);
    });

    test('beyond the list the last delta (200) repeats', () {
      final l5 = svc.infoFor(650);
      expect([l5.level, l5.currentLevelFloorXp, l5.nextLevelXp], [5, 650, 850]);
      final l7 = svc.infoFor(1100);
      expect(
        [l7.level, l7.currentLevelFloorXp, l7.nextLevelXp],
        [7, 1050, 1250],
      );
    });
  });

  group('ScoreService', () {
    const stars = StarPolicy(
      threeStars: Fraction(1, 1),
      twoStars: Fraction(2, 3),
      oneStar: Fraction(1, 3),
    );

    test('70% on 3 questions needs 3 correct; 2/3 passes with 2', () {
      const pct70 = ScoreService(
        stars: stars,
        pass: PassPolicy(minRatio: Fraction(70, 100)),
      );
      const twoThirds = ScoreService(
        stars: stars,
        pass: PassPolicy(minRatio: Fraction(2, 3)),
      );
      expect(pct70.score(correct: 2, total: 3).passed, isFalse);
      expect(pct70.score(correct: 3, total: 3).passed, isTrue);
      expect(twoThirds.score(correct: 2, total: 3).passed, isTrue);
      expect(twoThirds.score(correct: 1, total: 3).passed, isFalse);
    });

    test('stars from policy fractions; perfect flag', () {
      const s = ScoreService(
        stars: stars,
        pass: PassPolicy(minRatio: Fraction(2, 3)),
      );
      expect(s.score(correct: 3, total: 3).stars, 3);
      expect(s.score(correct: 3, total: 3).perfect, isTrue);
      expect(s.score(correct: 2, total: 3).stars, 2);
      expect(s.score(correct: 1, total: 3).stars, 1);
      expect(s.score(correct: 0, total: 3).stars, 0);
      expect(s.score(correct: 0, total: 0).passed, isFalse);
    });
  });

  group('RewardCalculator', () {
    const policy = RewardPolicy(
      xpPerCorrectAnswer: 10,
      levelCompleteXp: 20,
      perfectBonusXp: 20,
      perfectBonusCoins: 10,
      replayXpPercent: 20,
      replayCoinPercent: 0,
      awardCorrectAnswerXpOnFail: true,
    );
    const calc = RewardCalculator(policy);
    const level = Level(
      id: 'lv',
      chapterId: 'c',
      order: 1,
      title: 't',
      description: '',
      lessonId: 'l',
      questionIds: ['a', 'b', 'c'],
      coinReward: 15,
    );
    QuizScore sc(int c, {bool passed = true}) => QuizScore(
      correct: c,
      total: 3,
      stars: c,
      passed: passed,
      perfect: c == 3,
    );

    test('first clear perfect: per-correct + complete + perfect bonus', () {
      final r = calc.levelReward(level: level, score: sc(3), isReplay: false);
      expect(r.totalXp, 30 + 20 + 20);
      expect(r.totalCoins, 15 + 10);
      expect(r.lines, hasLength(3));
    });

    test('level.xpReward overrides levelCompleteXp', () {
      const lv = Level(
        id: 'lv',
        chapterId: 'c',
        order: 1,
        title: 't',
        description: '',
        lessonId: 'l',
        questionIds: ['a', 'b', 'c'],
        xpReward: 50,
        coinReward: 0,
      );
      final r = calc.levelReward(level: lv, score: sc(2), isReplay: false);
      expect(r.totalXp, 20 + 50);
      expect(r.totalCoins, 0);
    });

    test('replay applies replay percentages (20% XP, 0 coins)', () {
      final r = calc.levelReward(level: level, score: sc(3), isReplay: true);
      expect(r.totalXp, (30 * 20 ~/ 100) + (20 * 20 ~/ 100) + (20 * 20 ~/ 100));
      expect(r.totalCoins, 0);
    });

    test('fail: only per-correct XP, no coins', () {
      final r = calc.levelReward(
        level: level,
        score: sc(1, passed: false),
        isReplay: false,
      );
      expect(r.totalXp, 10);
      expect(r.totalCoins, 0);
    });

    test('fail with awardCorrectAnswerXpOnFail=false gives nothing', () {
      const c = RewardCalculator(
        RewardPolicy(
          xpPerCorrectAnswer: 10,
          levelCompleteXp: 20,
          perfectBonusXp: 20,
          perfectBonusCoins: 10,
          replayXpPercent: 20,
          replayCoinPercent: 0,
          awardCorrectAnswerXpOnFail: false,
        ),
      );
      final r = c.levelReward(
        level: level,
        score: sc(1, passed: false),
        isReplay: false,
      );
      expect(r.totalXp, 0);
      expect(r.totalCoins, 0);
    });
  });

  group('LivesEngine', () {
    const policy = LivesPolicy(
      maxLives: 5,
      regenerationSeconds: 1200,
      refillCostCoins: 50,
      outOfLivesBehavior: OutOfLivesBehavior.endSession,
      startingLives: 5,
    );
    const engine = LivesEngine(policy, enabled: true);
    final t0 = DateTime(2026, 10, 2, 10);

    test('losing a life starts the regen anchor; 40 min at 20 min adds 2', () {
      var s = engine.initial(t0);
      s = engine.loseOne(engine.refresh(s, t0).state, t0);
      s = engine.loseOne(engine.refresh(s, t0).state, t0);
      s = engine.loseOne(engine.refresh(s, t0).state, t0);
      expect(s.current, 2);
      final snap = engine.refresh(s, t0.add(const Duration(minutes: 40)));
      expect(snap.state.current, 4);
      expect(snap.secondsToNextLife, 1200);
      final later = engine.refresh(s, t0.add(const Duration(minutes: 45)));
      expect(later.secondsToNextLife, 900);
    });

    test('regen is capped at max', () {
      var s = engine.initial(t0);
      s = engine.loseOne(s, t0);
      final snap = engine.refresh(s, t0.add(const Duration(minutes: 40)));
      expect(snap.state.current, 5);
      expect(snap.state.regenAnchor, isNull);
      expect(snap.secondsToNextLife, isNull);
    });

    test('clock rollback freezes regen and never moves lastKnown back', () {
      var s = engine.initial(t0);
      s = engine.loseOne(engine.refresh(s, t0).state, t0);
      final back = engine.refresh(s, t0.subtract(const Duration(hours: 1)));
      expect(back.rollbackDetected, isTrue);
      expect(back.state.current, 4);
      expect(back.state.lastKnownWallClock, t0);
      expect(back.secondsToNextLife, isNull);
      final fwd = engine.refresh(
        back.state,
        t0.add(const Duration(minutes: 20)),
      );
      expect(fwd.rollbackDetected, isFalse);
      expect(fwd.state.current, 5);
    });

    test('regen disabled => no time regeneration', () {
      const e = LivesEngine(
        LivesPolicy(
          maxLives: 5,
          regenerationSeconds: null,
          refillCostCoins: null,
          outOfLivesBehavior: OutOfLivesBehavior.endSession,
          startingLives: 5,
        ),
        enabled: true,
      );
      final s = e.loseOne(e.initial(t0), t0);
      final snap = e.refresh(s, t0.add(const Duration(days: 3)));
      expect(snap.state.current, 4);
      expect(snap.secondsToNextLife, isNull);
    });

    test('never below zero', () {
      var s = const LivesState(current: 0);
      s = engine.loseOne(s, t0);
      expect(s.current, 0);
    });
  });

  group('StreakEngine', () {
    const engine = StreakEngine(
      StreakPolicy(
        milestones: [
          StreakMilestone(days: 3, rewardXp: 50, rewardCoins: 20),
          StreakMilestone(days: 7, rewardXp: 100, rewardCoins: 50),
        ],
      ),
    );

    test('first activity starts streak at 1', () {
      final u = engine.recordActivity(StreakState.empty, '2026-10-02');
      expect(u.state.current, 1);
      expect(u.state.longest, 1);
      expect(u.state.runStartDateKey, '2026-10-02');
      expect(u.changed, isTrue);
    });

    test('same day does not double count', () {
      final s1 = engine.recordActivity(StreakState.empty, '2026-10-02').state;
      final u = engine.recordActivity(s1, '2026-10-02');
      expect(u.state.current, 1);
      expect(u.changed, isFalse);
    });

    test('next day +1 and milestone reached at 3; across month boundary', () {
      var s = engine.recordActivity(StreakState.empty, '2026-09-30').state;
      s = engine.recordActivity(s, '2026-10-01').state;
      final u = engine.recordActivity(s, '2026-10-02');
      expect(u.state.current, 3);
      expect(u.reachedMilestones.single.days, 3);
      expect(
        StreakEngine.milestoneKey('g', u.state.runStartDateKey!, 3),
        'g:streak:2026-09-30:3',
      );
    });

    test('gap resets to 1 and keeps longest', () {
      var s = engine.recordActivity(StreakState.empty, '2026-10-01').state;
      s = engine.recordActivity(s, '2026-10-02').state;
      final u = engine.recordActivity(s, '2026-10-05');
      expect(u.state.current, 1);
      expect(u.state.longest, 2);
      expect(u.state.runStartDateKey, '2026-10-05');
    });

    test('view shows 0 when streak is broken', () {
      var s = engine.recordActivity(StreakState.empty, '2026-10-01').state;
      expect(engine.displayCurrent(s, '2026-10-02'), 1);
      expect(engine.displayCurrent(s, '2026-10-04'), 0);
    });
  });

  group('calendar helpers', () {
    test('dateKeyOf uses the local calendar date', () {
      expect(dateKeyOf(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
      expect(dateKeyOf(DateTime(2026, 1, 6, 0, 1)), '2026-01-06');
      expect(daysBetweenKeys('2026-02-28', '2026-03-01'), 1);
      expect(daysBetweenKeys('2026-03-28', '2026-03-29'), 1);
    });

    test('FakeClock is mutable', () {
      final c = FakeClock(DateTime(2026, 1, 1));
      c.advance(const Duration(hours: 2));
      expect(c.now(), DateTime(2026, 1, 1, 2));
      c.set(DateTime(2025, 1, 1));
      expect(c.now(), DateTime(2025, 1, 1));
    });
  });

  group('deterministic random', () {
    test('fnv1a32 is the reference FNV-1a', () {
      expect(fnv1a32(''), 0x811c9dc5);
      expect(fnv1a32('a'), 0xe40c292c);
      expect(fnv1a32('foobar'), 0xbf9cf968);
    });

    test('seeded shuffle is reproducible', () {
      final a = DeterministicRandom.fromString('x').shuffled([1, 2, 3, 4, 5]);
      final b = DeterministicRandom.fromString('x').shuffled([1, 2, 3, 4, 5]);
      expect(a, b);
      expect(a.toSet(), {1, 2, 3, 4, 5});
    });
  });

  group('DailyChallengeGenerator', () {
    late ContentPack pack;
    setUp(() async {
      final p = FixturePack.miniHistory();
      p.question('q_8')['type'] = 'drag_and_drop'; // blocks lv_3
      pack = (await p.load()).pack;
    });
    const gen = DailyChallengeGenerator();

    test('deterministic per date, different next date, only playable', () {
      final a = gen.pick(
        gameId: 'g',
        dateKey: '2026-10-02',
        pack: pack,
        count: 5,
      );
      final b = gen.pick(
        gameId: 'g',
        dateKey: '2026-10-02',
        pack: pack,
        count: 5,
      );
      final c = gen.pick(
        gameId: 'g',
        dateKey: '2026-10-03',
        pack: pack,
        count: 5,
      );
      expect(a, b);
      expect(a, hasLength(5));
      expect(a.toSet(), hasLength(5));
      expect(c, isNot(equals(a)));
      // lv_3 is blocked => none of its questions are eligible.
      expect(a.toSet().intersection({'q_7', 'q_8', 'q_9'}), isEmpty);
    });

    test('bank smaller than count => all, no duplicates', () {
      final a = gen.pick(
        gameId: 'g',
        dateKey: '2026-10-02',
        pack: pack,
        count: 50,
      );
      expect(a.toSet(), {'q_1', 'q_2', 'q_3', 'q_4', 'q_5', 'q_6'});
      expect(a, hasLength(6));
    });
  });

  group('AchievementEvaluator', () {
    const def = AchievementDef(
      id: 'a',
      title: 't',
      description: '',
      criteriaType: AchievementCriteria.correctAnswers,
      targetCount: 5,
      rewardCoins: 1,
    );
    const ev = AchievementEvaluator();
    AchievementMetrics m(int correct) => AchievementMetrics(
      levelsCompleted: 0,
      perfectLevels: 0,
      correctAnswers: correct,
      longestStreak: 0,
      dailyChallengesCompleted: 0,
      totalXp: 0,
    );

    test('progress clamps, states transition', () {
      expect(
        ev.evaluate(def, m(3), claimed: false).state,
        AchievementState.inProgress,
      );
      final v = ev.evaluate(def, m(9), claimed: false);
      expect(v.state, AchievementState.claimable);
      expect(v.current, 5);
      expect(
        ev.evaluate(def, m(9), claimed: true).state,
        AchievementState.claimed,
      );
      expect(ev.newlyClaimable([def], m(3), m(5), {}).single.def.id, 'a');
      expect(ev.newlyClaimable([def], m(5), m(6), {}), isEmpty);
    });
  });

  group('Question handlers', () {
    final reg = QuestionTypeRegistry.defaults();
    test('evaluate by option id, not index', () {
      final q = reg.handlerFor('multiple_choice')!.parse({
        'id': 'q',
        'prompt': 'p',
        'options': [
          {'id': 'zz', 'text': 'x'},
          {'id': 'aa', 'text': 'y'},
        ],
        'correctOptionId': 'aa',
        'explanation': 'e',
      }, _review);
      final h = reg.handlerFor(q.type)!;
      expect(h.isCorrect(q, 'aa'), isTrue);
      expect(h.isCorrect(q, 'zz'), isFalse);
      expect(h.isCorrect(q, '1'), isFalse);
    });

    test('a new type is supported by registering a handler', () {
      final r = QuestionTypeRegistry.defaults()
        ..register(const ChoiceQuestionHandler('image_choice'));
      expect(r.handlerFor('image_choice'), isNotNull);
    });
  });

  group('Nickname', () {
    test('trims, collapses spaces, unicode letters ok', () {
      expect(
        normalizeNickname('  Budi   Santoso ', defaultNickname: 'D'),
        'Budi Santoso',
      );
      expect(normalizeNickname('Zoë 7', defaultNickname: 'D'), 'Zoë 7');
      expect(
        normalizeNickname('   ', defaultNickname: 'Petualang'),
        'Petualang',
      );
    });

    test('rejects too short, too long and symbols', () {
      expect(
        () => normalizeNickname('ab', defaultNickname: 'D'),
        throwsA(isA<NicknameInvalid>()),
      );
      expect(
        () => normalizeNickname('a' * 21, defaultNickname: 'D'),
        throwsA(isA<NicknameInvalid>()),
      );
      expect(
        () => normalizeNickname('bad<script>', defaultNickname: 'D'),
        throwsA(isA<NicknameInvalid>()),
      );
    });
  });

  group('IdGenerator', () {
    test('sequential and random ids are unique', () {
      final s = SequentialIdGenerator(prefix: 's');
      expect([s.newId(), s.newId()], ['s-1', 's-2']);
      final r = RandomIdGenerator();
      final ids = {for (var i = 0; i < 100; i++) r.newId()};
      expect(ids, hasLength(100));
      expect(ids.first, matches(RegExp(r'^[0-9a-f-]{36}$')));
    });
  });
}
