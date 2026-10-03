// Same engine, different topic pack (cooking_demo test fixture): proves the
// engine has no topic conditionals. The cooking pack is NOT a product.
import 'package:eduquest/domain/engine/engine_api.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/engine_harness.dart';
import '../../fixtures/fixture_pack.dart';

void main() {
  late EngineHarness h;
  tearDown(() => h.dispose());

  test('cooking_demo: onboard, play, complete, unlock, daily', () async {
    h = await EngineHarness.create(pack: FixturePack.cookingDemo());
    final e = h.engine;
    expect(e.config.currencyName, 'Bintang');

    await e.completeOnboarding(nickname: '', avatarId: 'chef_b');
    final home = await e.loadHome();
    expect(home.profile.nickname, 'Koki Muda');
    expect(home.currencyName, 'Bintang');
    expect(home.lives.enabled, isFalse);
    expect(home.continueLevel!.level.id, 'knife_skills');
    expect((await e.loadLevel('boiling')).status, LevelStatus.locked);

    // shuffleOptions=false => options keep pack order.
    final s = await h.startLevel('knife_skills');
    expect(s.questions.first.options.map((o) => o.id), ['o1', 'o2', 'o3']);
    final fbs = await h.answer(s, correct: 1); // 1/2 passes at 1/2 policy
    expect(fbs.last.livesLost, 0);
    final r = await e.completeSession(s.sessionId);
    expect(r.passed, isTrue);
    expect(r.stars, 2);
    expect(r.totalXp, 5 + 15);
    expect(r.totalCoins, 4);
    expect(r.nextLevelId, 'boiling');
    expect(r.nextLevelUnlocked, isTrue);
    expect((await e.loadLevel('boiling')).status, LevelStatus.unlocked);
    expect(r.newlyClaimableAchievements.single.def.id, 'first_dish');

    final again = await e.completeSession(s.sessionId);
    expect(again.alreadyApplied, isTrue);
    expect((await e.loadProfile()).profile.coins, 4);

    // Wrong answers never cost lives (lives disabled in this pack).
    final r2 = await h.playLevel('boiling', correct: 0);
    expect(r2.passed, isFalse);
    expect(r2.totalXp, 0, reason: 'awardCorrectAnswerXpOnFail=false');
    expect(await e.startLevelQuiz('boiling'), isA<QuizStarted>());

    final daily = await e.startDailyChallenge();
    expect(daily, isA<QuizStarted>());
    final ds = (daily as QuizStarted).session;
    expect(ds.questions, hasLength(3));
    await h.answer(ds, correct: 3);
    final dr = await e.completeSession(ds.sessionId);
    expect([dr.totalXp, dr.totalCoins], [30, 5]);
    expect((await e.claimAchievement('first_dish')), isA<ClaimSucceeded>());
    expect((await e.loadProfile()).profile.coins, 4 + 5 + 2);
  });
}
