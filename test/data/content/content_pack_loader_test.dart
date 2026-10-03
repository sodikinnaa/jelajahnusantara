import 'package:eduquest/data/content/file_content_source.dart';
import 'package:eduquest/domain/config/game_config.dart';
import 'package:eduquest/domain/models/content.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/fixture_pack.dart';

void main() {
  group('happy path (file fixture)', () {
    test('loads config and pack from disk with FileContentSource', () async {
      final loaded = await ContentPackLoader(
        FileContentSource('test/fixtures/content'),
      ).load('mini_history', strict: true);

      final c = loaded.config;
      expect(c.gameId, 'mini_history');
      expect(c.currencyName, 'Koin');
      expect(c.features.adsEnabled, isFalse);
      expect(c.policy.status, 'provisional_demo');
      expect(c.policy.isProvisional, isTrue);
      expect(c.policy.pass.minRatio.numerator, 2);
      expect(c.policy.pass.minRatio.denominator, 3);
      expect(c.policy.lives.regenerationSeconds, 1200);
      expect(c.policy.lives.outOfLivesBehavior, OutOfLivesBehavior.endSession);
      expect(c.policy.streak.milestones.map((m) => m.days), [3, 7]);
      expect(c.policy.onboarding.avatarIds, hasLength(3));
      expect(c.policy.calendar, CalendarPolicy.deviceLocalDate);

      final p = loaded.pack;
      expect(p.packId, 'mini_history');
      expect(p.chapters.single.id, 'ch_1');
      expect(p.levels.map((l) => l.id), ['lv_1', 'lv_2', 'lv_3']);
      expect(p.levels[1].xpReward, 30);
      expect(p.levels[0].xpReward, isNull);
      expect(p.levels[1].unlockRequirement, 'lv_1');
      expect(p.questions, hasLength(9));
      expect(p.questions['q_2'], isA<ChoiceQuestion>());
      expect((p.questions['q_1'] as ChoiceQuestion).correctOptionId, 'b');
      expect(p.lessons['ls_2']!.image, 'assets/brands/history/missing.png');
      expect(p.achievements, hasLength(6));
      expect(p.achievements[1].rewardXp, 5);
      expect(p.achievements[0].rewardXp, 0);
      expect(p.issues, isEmpty);
      expect(p.blockedLevels, isEmpty);
      expect(p.review.status, 'needs_human_review');
    });

    test('nullable regen/refill disable those features', () async {
      final pack = FixturePack.miniHistory();
      final lives = pack.policy['lives'] as Map<String, dynamic>;
      lives['regenerationSeconds'] = null;
      lives['refillCostCoins'] = null;
      final loaded = await pack.load();
      expect(loaded.config.policy.lives.regenerationSeconds, isNull);
      expect(loaded.config.policy.lives.refillCostCoins, isNull);
    });
  });

  group('fatal config errors', () {
    test('malformed JSON throws ContentLoadException', () async {
      final pack = FixturePack.miniHistory();
      pack.rawOverrides['levels.json'] = '[{"id": "lv_1", ';
      await expectLater(
        pack.load(),
        throwsA(
          isA<ContentLoadException>().having(
            (e) => e.message,
            'message',
            contains('levels.json'),
          ),
        ),
      );
    });

    test('missing required config field throws ContentLoadException', () async {
      final pack = FixturePack.miniHistory();
      pack.config.remove('gameId');
      await expectLater(
        pack.load(),
        throwsA(
          isA<ContentLoadException>().having(
            (e) => e.message,
            'message',
            contains('gameId'),
          ),
        ),
      );
    });

    test('adsEnabled=true is rejected for V1', () async {
      final pack = FixturePack.miniHistory();
      pack.features['adsEnabled'] = true;
      await expectLater(
        pack.load(),
        throwsA(
          isA<ContentLoadException>().having(
            (e) => e.message,
            'message',
            contains('ads-free'),
          ),
        ),
      );
    });

    test('minEngineVersion newer than engine is rejected', () async {
      final pack = FixturePack.miniHistory();
      pack.config['minEngineVersion'] = '2.0.0';
      await expectLater(pack.load(), throwsA(isA<ContentLoadException>()));
    });
  });

  group('broken references', () {
    test(
      'non-strict: level with missing question is blocked, still listed',
      () async {
        final pack = FixturePack.miniHistory();
        (pack.level('lv_2')['questionIds'] as List).add('q_missing');
        final loaded = await pack.load();
        final p = loaded.pack;
        expect(p.levels.map((l) => l.id), contains('lv_2'));
        expect(p.blockedLevels['lv_2']!.code, 'broken_reference');
        expect(p.blockedLevels.containsKey('lv_1'), isFalse);
        expect(
          p.issues.where((i) => i.code == 'broken_reference').single.message,
          contains('q_missing'),
        );
      },
    );

    test('question repeated inside one level blocks that level', () async {
      final pack = FixturePack.miniHistory();
      final qids = pack.level('lv_2')['questionIds'] as List;
      qids.add(qids.first);
      final p = (await pack.load()).pack;
      expect(p.blockedLevels['lv_2']!.code, 'broken_reference');
      expect(p.issues.any((i) => i.code == 'duplicate_id'), isTrue);
      expect(p.blockedLevels.containsKey('lv_1'), isFalse);
    });

    test('cyclic unlockRequirement is reported and blocks the cycle', () async {
      final pack = FixturePack.miniHistory();
      pack.level('lv_1')['unlockRequirement'] = 'lv_2'; // lv_2 needs lv_1
      final p = (await pack.load()).pack;
      expect(p.blockedLevels['lv_1']!.code, 'broken_reference');
      expect(p.blockedLevels['lv_2']!.code, 'broken_reference');
      expect(
        p.issues.where((i) => i.message.contains('cyclic')).length,
        greaterThanOrEqualTo(2),
      );
    });

    test('strict: throws BrokenReferenceException naming the ids', () async {
      final pack = FixturePack.miniHistory();
      pack.level('lv_3')['lessonId'] = 'ls_ghost';
      pack.level('lv_2')['unlockRequirement'] = 'lv_ghost';
      await expectLater(
        pack.load(strict: true),
        throwsA(
          isA<BrokenReferenceException>()
              .having((e) => e.toString(), 'text', contains('ls_ghost'))
              .having((e) => e.toString(), 'text', contains('lv_ghost'))
              .having((e) => e.issues.length, 'issues', 2),
        ),
      );
    });

    test('missing chapter blocks level', () async {
      final pack = FixturePack.miniHistory();
      pack.level('lv_1')['chapterId'] = 'ch_ghost';
      final p = (await pack.load()).pack;
      expect(p.blockedLevels['lv_1']!.code, 'broken_reference');
      expect(p.levels.map((l) => l.id), contains('lv_1'));
    });

    test('duplicate level id reported as duplicate_id and blocked', () async {
      final pack = FixturePack.miniHistory();
      pack.levels.add(Map<String, dynamic>.from(pack.level('lv_3')));
      final p = (await pack.load()).pack;
      expect(p.issues.map((i) => i.code), contains('duplicate_id'));
      expect(p.blockedLevels['lv_3']!.code, 'broken_reference');
    });

    test('duplicate question id reported', () async {
      final pack = FixturePack.miniHistory();
      final dup = Map<String, dynamic>.from(pack.question('q_1'));
      pack.questions.add(dup);
      final p = (await pack.load()).pack;
      expect(
        p.issues.where((i) => i.code == 'duplicate_id').single.entityId,
        'q_1',
      );
      expect(p.blockedLevels['lv_1']!.code, 'broken_reference');
    });
  });

  group('malformed questions', () {
    Future<ContentPack> loadWith(
      void Function(Map<String, dynamic> q) mutate,
    ) async {
      final pack = FixturePack.miniHistory();
      mutate(pack.question('q_4'));
      return (await pack.load()).pack;
    }

    void expectMalformed(ContentPack p) {
      expect(p.issues.map((i) => i.code), contains('malformed_question'));
      expect(p.blockedLevels['lv_2']!.code, 'malformed_question');
      expect(p.blockedLevels.containsKey('lv_1'), isFalse);
      expect(p.levels.map((l) => l.id), contains('lv_2'));
    }

    test('correctOptionId not among options', () async {
      expectMalformed(await loadWith((q) => q['correctOptionId'] = 'zz'));
    });

    test('duplicate option ids', () async {
      expectMalformed(
        await loadWith(
          (q) => q['options'] = [
            {'id': 'a', 'text': 'x'},
            {'id': 'a', 'text': 'y'},
            {'id': 'b', 'text': 'z'},
          ],
        ),
      );
    });

    test('fewer than two options', () async {
      expectMalformed(
        await loadWith(
          (q) => q['options'] = [
            {'id': 'a', 'text': 'x'},
          ],
        ),
      );
    });

    test('empty prompt', () async {
      expectMalformed(await loadWith((q) => q['prompt'] = '  '));
    });

    test('true_false with three options', () async {
      final pack = FixturePack.miniHistory();
      (pack.question('q_5')['options'] as List).add({'id': 'x', 'text': '?'});
      final p = (await pack.load()).pack;
      expect(
        p.issues.where((i) => i.code == 'malformed_question').single.entityId,
        'q_5',
      );
      expect(p.blockedLevels['lv_2']!.code, 'malformed_question');
    });

    test('strict mode also rejects malformed questions', () async {
      final pack = FixturePack.miniHistory();
      pack.question('q_4')['correctOptionId'] = 'zz';
      await expectLater(
        pack.load(strict: true),
        throwsA(isA<BrokenReferenceException>()),
      );
    });
  });

  test(
    'unknown question type blocks only affected level, never dropped',
    () async {
      final pack = FixturePack.miniHistory();
      pack.question('q_8')['type'] = 'drag_and_drop';
      final p = (await pack.load()).pack;
      expect(p.questions['q_8'], isA<UnsupportedQuestion>());
      expect(p.questions['q_8']!.type, 'drag_and_drop');
      expect(p.questions, hasLength(9));
      expect(
        p.issues
            .where((i) => i.code == 'unknown_question_type')
            .single
            .entityId,
        'q_8',
      );
      expect(p.blockedLevels.keys, ['lv_3']);
      expect(p.blockedLevels['lv_3']!.code, 'unsupported_question_type');
      expect(p.levels.map((l) => l.id), ['lv_1', 'lv_2', 'lv_3']);
    },
  );

  test('unknown achievement criteria => warning, excluded', () async {
    final pack = FixturePack.miniHistory();
    pack.achievements.add({
      'id': 'ach_weird',
      'title': 'Weird',
      'description': '?',
      'criteriaType': 'moon_phases',
      'targetCount': 1,
      'rewardCoins': 1,
    });
    final p = (await pack.load(strict: true)).pack;
    expect(p.achievements.map((a) => a.id), isNot(contains('ach_weird')));
    final issue = p.issues.single;
    expect(issue.code, 'unknown_criteria');
    expect(issue.severity, ContentIssueSeverity.warning);
  });

  test('levels sorted by chapter order then level order', () async {
    final pack = FixturePack.miniHistory();
    pack.chapters.insert(0, {
      'id': 'ch_2',
      'order': 2,
      'title': 'B2',
      'description': '',
    });
    pack.levels.insert(0, {
      'id': 'lv_b1',
      'chapterId': 'ch_2',
      'order': 1,
      'title': 'B',
      'description': '',
      'lessonId': 'ls_1',
      'questionIds': ['q_1'],
      'coinReward': 0,
      'unlockRequirement': 'lv_3',
    });
    final p = (await pack.load(strict: true)).pack;
    expect(p.chapters.map((c) => c.id), ['ch_1', 'ch_2']);
    expect(p.levels.map((l) => l.id), ['lv_1', 'lv_2', 'lv_3', 'lv_b1']);
  });
}
