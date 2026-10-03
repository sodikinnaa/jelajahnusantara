// Content pack loading & validation (data layer). Topic-agnostic: the same
// loader reads any pack that follows the schema (history, cooking, ...).
// Web-safe: no dart:io here (see file_content_source.dart for disk access).
import 'dart:convert';

import '../../domain/achievements/achievement_evaluator.dart';
import '../../domain/config/game_config.dart';
import '../../domain/models/content.dart';
import '../../domain/quiz/question_types.dart';

/// Abstraction over where pack files come from (Flutter assets, disk, memory).
abstract class ContentSource {
  Future<String> read(String relativePath);
}

/// In-memory files keyed by relative path, e.g. `pack/config.json`.
class MapContentSource implements ContentSource {
  MapContentSource(this.files);
  final Map<String, String> files;

  @override
  Future<String> read(String relativePath) async {
    final content = files[relativePath];
    if (content == null) {
      throw StateError('content file not found: $relativePath');
    }
    return content;
  }
}

/// Fatal: the pack (or config) cannot be used at all. Bootstrap shows an
/// error screen with [message].
class ContentLoadException implements Exception {
  const ContentLoadException(this.message);
  final String message;
  @override
  String toString() => 'ContentLoadException: $message';
}

/// Thrown in strict mode when the pack has error-severity issues.
class BrokenReferenceException implements Exception {
  const BrokenReferenceException(this.issues);
  final List<ContentIssue> issues;
  @override
  String toString() =>
      'BrokenReferenceException: ${issues.length} content error(s):\n'
      '${issues.map((i) => '  $i').join('\n')}';
}

class LoadedContent {
  const LoadedContent({required this.config, required this.pack});
  final GameConfig config;
  final ContentPack pack;
}

class ContentPackLoader {
  ContentPackLoader(this.source, {QuestionTypeRegistry? registry})
    : registry = registry ?? QuestionTypeRegistry.defaults();

  final ContentSource source;
  final QuestionTypeRegistry registry;

  static const supportedSchemaMajor = 1;

  Future<LoadedContent> load(
    String packDir, {
    bool strict = false,
    String engineVersion = '1.0.0',
  }) async {
    final configJson = _asMap(
      await _readJson(packDir, 'config.json'),
      'config.json',
    );
    final config = _parseConfig(configJson, engineVersion);

    final chaptersRaw = _asList(
      await _readJson(packDir, 'chapters.json'),
      'chapters.json',
    );
    final levelsRaw = _asList(
      await _readJson(packDir, 'levels.json'),
      'levels.json',
    );
    final lessonsRaw = _asList(
      await _readJson(packDir, 'lessons.json'),
      'lessons.json',
    );
    final questionsRaw = _asList(
      await _readJson(packDir, 'questions.json'),
      'questions.json',
    );
    final achievementsRaw = _asList(
      await _readJson(packDir, 'achievements.json'),
      'achievements.json',
    );

    final issues = <ContentIssue>[];
    void error(String code, String? id, String message) => issues.add(
      ContentIssue(
        severity: ContentIssueSeverity.error,
        code: code,
        message: message,
        entityId: id,
      ),
    );

    // Chapters.
    final chapters = <String, Chapter>{};
    final badChapters = <String>{};
    for (final (i, raw) in chaptersRaw.indexed) {
      final r = _Obj(_asMap(raw, 'chapters.json[$i]'), 'chapters.json[$i]');
      final c = Chapter(
        id: r.str('id'),
        order: r.integer('order'),
        title: r.str('title'),
        description: r.optStr('description') ?? '',
      );
      if (chapters.containsKey(c.id)) {
        error('duplicate_id', c.id, 'duplicate chapter id "${c.id}"');
        badChapters.add(c.id);
        continue;
      }
      chapters[c.id] = c;
    }

    // Lessons.
    final lessons = <String, Lesson>{};
    final badLessons = <String>{};
    for (final (i, raw) in lessonsRaw.indexed) {
      final r = _Obj(_asMap(raw, 'lessons.json[$i]'), 'lessons.json[$i]');
      final l = Lesson(
        id: r.str('id'),
        title: r.str('title'),
        subtitle: r.optStr('subtitle') ?? '',
        paragraphs: r.strList('paragraphs'),
        image: _nonEmpty(r.optStr('image')),
        funFact: _nonEmpty(r.optStr('funFact')),
        highlights: r.optStrList('highlights'),
        review: _parseReview(r.raw['review'], r.path),
      );
      if (lessons.containsKey(l.id)) {
        error('duplicate_id', l.id, 'duplicate lesson id "${l.id}"');
        badLessons.add(l.id);
        continue;
      }
      lessons[l.id] = l;
    }

    // Questions: unknown types and malformed shapes are kept as
    // UnsupportedQuestion so they are never silently dropped.
    final questions = <String, Question>{};
    final badQuestions = <String>{};
    final malformedQuestions = <String>{};
    final unsupportedQuestions = <String>{};
    for (final (i, raw) in questionsRaw.indexed) {
      final path = 'questions.json[$i]';
      final map = _asMap(raw, path);
      final r = _Obj(map, path);
      final id = r.str('id');
      final type = r.str('type');
      final review = _parseReview(map['review'], path);
      if (questions.containsKey(id)) {
        error('duplicate_id', id, 'duplicate question id "$id"');
        badQuestions.add(id);
        continue;
      }
      final handler = registry.handlerFor(type);
      if (handler == null) {
        error(
          'unknown_question_type',
          id,
          'question "$id" has unsupported type "$type"',
        );
        unsupportedQuestions.add(id);
        questions[id] = UnsupportedQuestion(
          id: id,
          type: type,
          review: review,
          reason: 'unsupported question type "$type"',
        );
        continue;
      }
      try {
        questions[id] = handler.parse(map, review);
      } on QuestionFormatException catch (e) {
        error('malformed_question', id, 'question "$id": ${e.message}');
        malformedQuestions.add(id);
        questions[id] = UnsupportedQuestion(
          id: id,
          type: type,
          review: review,
          reason: 'malformed: ${e.message}',
        );
      }
    }

    // Levels.
    final levelsById = <String, Level>{};
    final levelOrder = <Level>[];
    final badLevels = <String>{};
    for (final (i, raw) in levelsRaw.indexed) {
      final r = _Obj(_asMap(raw, 'levels.json[$i]'), 'levels.json[$i]');
      final level = Level(
        id: r.str('id'),
        chapterId: r.str('chapterId'),
        order: r.integer('order'),
        title: r.str('title'),
        description: r.optStr('description') ?? '',
        lessonId: r.str('lessonId'),
        questionIds: r.strList('questionIds'),
        xpReward: r.optInt('xpReward'),
        coinReward: r.optInt('coinReward') ?? 0,
        unlockRequirement: _nonEmpty(r.optStr('unlockRequirement')),
      );
      if (levelsById.containsKey(level.id)) {
        error('duplicate_id', level.id, 'duplicate level id "${level.id}"');
        badLevels.add(level.id);
        continue;
      }
      levelsById[level.id] = level;
      levelOrder.add(level);
    }

    final blocked = <String, LevelBlock>{};
    void block(String levelId, String code, String message) => blocked
        .putIfAbsent(levelId, () => LevelBlock(code: code, message: message));

    for (final level in levelOrder) {
      final id = level.id;
      final refProblems = <String>[];
      if (badLevels.contains(id)) {
        refProblems.add('level id "$id" is duplicated');
      }
      if (!chapters.containsKey(level.chapterId)) {
        error(
          'broken_reference',
          id,
          'level "$id" references missing chapter "${level.chapterId}"',
        );
        refProblems.add('chapter ${level.chapterId}');
      } else if (badChapters.contains(level.chapterId)) {
        refProblems.add('duplicated chapter ${level.chapterId}');
      }
      if (!lessons.containsKey(level.lessonId)) {
        error(
          'broken_reference',
          id,
          'level "$id" references missing lesson "${level.lessonId}"',
        );
        refProblems.add('lesson ${level.lessonId}');
      } else if (badLessons.contains(level.lessonId)) {
        refProblems.add('duplicated lesson ${level.lessonId}');
      }
      if (level.questionIds.isEmpty) {
        error('broken_reference', id, 'level "$id" has no questions');
        refProblems.add('no questions');
      }
      for (final qid in level.questionIds) {
        if (!questions.containsKey(qid)) {
          error(
            'broken_reference',
            id,
            'level "$id" references missing question "$qid"',
          );
          refProblems.add('question $qid');
        } else if (badQuestions.contains(qid)) {
          refProblems.add('duplicated question $qid');
        }
      }
      final seenQids = <String>{};
      for (final qid in level.questionIds) {
        if (!seenQids.add(qid)) {
          error(
            'duplicate_id',
            id,
            'level "$id" lists question "$qid" more than once',
          );
          refProblems.add('repeated question $qid');
        }
      }
      final req = level.unlockRequirement;
      if (req != null && !levelsById.containsKey(req)) {
        error(
          'broken_reference',
          id,
          'level "$id" unlockRequirement references missing level "$req"',
        );
        refProblems.add('unlock requirement $req');
      } else if (req != null) {
        // Walk the requirement chain; returning to this level is a cycle
        // that would keep it locked forever.
        final visited = <String>{id};
        String? cur = req;
        while (cur != null) {
          if (!visited.add(cur)) {
            if (cur == id) {
              error(
                'broken_reference',
                id,
                'level "$id" has a cyclic unlockRequirement chain',
              );
              refProblems.add('unlock cycle');
            }
            break;
          }
          cur = levelsById[cur]?.unlockRequirement;
        }
      }
      if (refProblems.isNotEmpty) {
        block(
          id,
          'broken_reference',
          'Konten level tidak lengkap (${refProblems.join(', ')}).',
        );
        continue;
      }
      final malformed = level.questionIds.where(malformedQuestions.contains);
      if (malformed.isNotEmpty) {
        block(
          id,
          'malformed_question',
          'Soal rusak: ${malformed.join(', ')}. Perlu pembaruan konten.',
        );
        continue;
      }
      final unsupported = level.questionIds.where(
        unsupportedQuestions.contains,
      );
      if (unsupported.isNotEmpty) {
        block(
          id,
          'unsupported_question_type',
          'Level ini memakai jenis soal yang belum didukung versi aplikasi '
              'ini. Perbarui aplikasi untuk memainkannya.',
        );
      }
    }

    // Achievements.
    final achievements = <AchievementDef>[];
    final achievementIds = <String>{};
    for (final (i, raw) in achievementsRaw.indexed) {
      final r = _Obj(
        _asMap(raw, 'achievements.json[$i]'),
        'achievements.json[$i]',
      );
      final def = AchievementDef(
        id: r.str('id'),
        title: r.str('title'),
        description: r.optStr('description') ?? '',
        criteriaType: r.str('criteriaType'),
        targetCount: r.integer('targetCount'),
        rewardCoins: r.optInt('rewardCoins') ?? 0,
        rewardXp: r.optInt('rewardXp') ?? 0,
      );
      if (!achievementIds.add(def.id)) {
        error('duplicate_id', def.id, 'duplicate achievement id "${def.id}"');
        continue;
      }
      if (!AchievementCriteria.known.contains(def.criteriaType)) {
        issues.add(
          ContentIssue(
            severity: ContentIssueSeverity.warning,
            code: 'unknown_criteria',
            message:
                'achievement "${def.id}" has unknown criteriaType '
                '"${def.criteriaType}"; excluded',
            entityId: def.id,
          ),
        );
        continue;
      }
      achievements.add(def);
    }

    if (strict) {
      final errors = issues
          .where((i) => i.severity == ContentIssueSeverity.error)
          .toList();
      if (errors.isNotEmpty) throw BrokenReferenceException(errors);
    }

    final sortedChapters = chapters.values.toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final chapterRank = {for (final (i, c) in sortedChapters.indexed) c.id: i};
    final sortedLevels = [...levelOrder]
      ..sort((a, b) {
        final ca = chapterRank[a.chapterId] ?? 1 << 30;
        final cb = chapterRank[b.chapterId] ?? 1 << 30;
        if (ca != cb) return ca.compareTo(cb);
        return a.order.compareTo(b.order);
      });

    final pack = ContentPack(
      packId: config.contentPackId,
      contentVersion: config.contentVersion,
      schemaVersion: config.schemaVersion,
      chapters: List.unmodifiable(sortedChapters),
      levels: List.unmodifiable(sortedLevels),
      lessons: Map.unmodifiable(lessons),
      questions: Map.unmodifiable(questions),
      achievements: List.unmodifiable(achievements),
      issues: List.unmodifiable(issues),
      blockedLevels: Map.unmodifiable(blocked),
      review: _parseReview(configJson['review'], 'config.json'),
    );
    return LoadedContent(config: config, pack: pack);
  }

  Future<Object?> _readJson(String packDir, String file) async {
    final path = packDir.isEmpty ? file : '$packDir/$file';
    final String text;
    try {
      text = await source.read(path);
    } catch (e) {
      throw ContentLoadException('Cannot read $path: $e');
    }
    try {
      return jsonDecode(text);
    } on FormatException catch (e) {
      throw ContentLoadException('Malformed JSON in $path: ${e.message}');
    }
  }

  GameConfig _parseConfig(Map<String, Object?> json, String engineVersion) {
    final r = _Obj(json, 'config.json');
    final schemaVersion = r.str('schemaVersion');
    final major = int.tryParse(schemaVersion.split('.').first);
    if (major != supportedSchemaMajor) {
      throw ContentLoadException(
        'config.json: unsupported schemaVersion "$schemaVersion" '
        '(engine supports $supportedSchemaMajor.x)',
      );
    }
    final minEngine = r.optStr('minEngineVersion');
    if (minEngine != null && _compareVersions(minEngine, engineVersion) > 0) {
      throw ContentLoadException(
        'config.json: pack requires engine >= $minEngine '
        '(this engine is $engineVersion)',
      );
    }

    final f = r.obj('features');
    final features = FeatureFlags(
      xpEnabled: f.boolean('xpEnabled'),
      livesEnabled: f.boolean('livesEnabled'),
      streakEnabled: f.boolean('streakEnabled'),
      achievementEnabled: f.boolean('achievementEnabled'),
      dailyChallengeEnabled: f.boolean('dailyChallengeEnabled'),
      adsEnabled: f.boolean('adsEnabled'),
    );
    if (features.adsEnabled) {
      throw const ContentLoadException(
        'config.json: features.adsEnabled is true, but the V1 build is '
        'ads-free (no ads SDK). Set adsEnabled to false.',
      );
    }

    final p = r.obj('policy');
    Fraction fraction(_Obj o, String key) {
      final fo = o.obj(key);
      final num = fo.integer('numerator');
      final den = fo.integer('denominator');
      if (den <= 0 || num < 0) {
        throw ContentLoadException('${fo.path}: invalid fraction $num/$den');
      }
      return Fraction(num, den);
    }

    final stars = p.obj('stars');
    final rw = p.obj('rewards');
    final lv = p.obj('lives');
    final maxLives = lv.integer('maxLives');
    final startingLives = lv.integer('startingLives');
    if (maxLives <= 0 || startingLives < 0 || startingLives > maxLives) {
      throw ContentLoadException(
        '${lv.path}: invalid lives max=$maxLives starting=$startingLives',
      );
    }
    final regen = lv.optInt('regenerationSeconds');
    if (regen != null && regen <= 0) {
      throw ContentLoadException('${lv.path}: regenerationSeconds must be > 0');
    }
    final behavior = switch (lv.str('outOfLivesBehavior')) {
      'end_session' => OutOfLivesBehavior.endSession,
      final other => throw ContentLoadException(
        '${lv.path}: unknown outOfLivesBehavior "$other"',
      ),
    };

    final thresholds = p.obj('progression').intList('levelXpThresholds');
    if (thresholds.isEmpty || thresholds.first != 0) {
      throw const ContentLoadException(
        'config.json policy.progression.levelXpThresholds must start at 0',
      );
    }
    for (var i = 1; i < thresholds.length; i++) {
      if (thresholds[i] <= thresholds[i - 1]) {
        throw const ContentLoadException(
          'config.json policy.progression.levelXpThresholds must be '
          'strictly increasing',
        );
      }
    }

    final milestones = [
      for (final (i, m) in p.obj('streak').list('milestones').indexed)
        () {
          final mo = _Obj(
            _asMap(m, 'policy.streak.milestones[$i]'),
            'policy.streak.milestones[$i]',
          );
          return StreakMilestone(
            days: mo.integer('days'),
            rewardXp: mo.optInt('rewardXp') ?? 0,
            rewardCoins: mo.optInt('rewardCoins') ?? 0,
          );
        }(),
    ]..sort((a, b) => a.days.compareTo(b.days));

    final dc = p.obj('dailyChallenge');
    final dcCount = dc.integer('questionCount');
    if (dcCount <= 0) {
      throw ContentLoadException('${dc.path}: questionCount must be > 0');
    }
    final quiz = p.obj('quiz');
    final ob = p.obj('onboarding');
    final avatars = ob.strList('avatarIds');
    if (avatars.isEmpty) {
      throw ContentLoadException('${ob.path}: avatarIds must not be empty');
    }
    final calendar = switch (p.str('calendar')) {
      'device_local_date' => CalendarPolicy.deviceLocalDate,
      final other => throw ContentLoadException(
        'config.json: unknown calendar policy "$other"',
      ),
    };

    return GameConfig(
      gameId: r.str('gameId'),
      appName: r.str('appName'),
      tagline: r.optStr('tagline') ?? '',
      contentPackId: r.str('contentPackId'),
      brandPackId: r.str('brandPack'),
      contentVersion: r.integer('contentVersion'),
      schemaVersion: schemaVersion,
      currencyName: r.str('currencyName'),
      features: features,
      policy: GameplayPolicy(
        status: p.str('status'),
        pass: PassPolicy(minRatio: fraction(p.obj('pass'), 'minRatio')),
        stars: StarPolicy(
          threeStars: fraction(stars, 'threeStars'),
          twoStars: fraction(stars, 'twoStars'),
          oneStar: fraction(stars, 'oneStar'),
        ),
        rewards: RewardPolicy(
          xpPerCorrectAnswer: rw.integer('xpPerCorrectAnswer'),
          levelCompleteXp: rw.integer('levelCompleteXp'),
          perfectBonusXp: rw.integer('perfectBonusXp'),
          perfectBonusCoins: rw.integer('perfectBonusCoins'),
          replayXpPercent: rw.integer('replayXpPercent'),
          replayCoinPercent: rw.integer('replayCoinPercent'),
          awardCorrectAnswerXpOnFail: rw.boolean('awardCorrectAnswerXpOnFail'),
        ),
        lives: LivesPolicy(
          maxLives: maxLives,
          regenerationSeconds: regen,
          refillCostCoins: lv.optInt('refillCostCoins'),
          outOfLivesBehavior: behavior,
          startingLives: startingLives,
        ),
        progression: ProgressionPolicy(
          levelXpThresholds: List.unmodifiable(thresholds),
        ),
        streak: StreakPolicy(milestones: List.unmodifiable(milestones)),
        dailyChallenge: DailyChallengePolicy(
          questionCount: dcCount,
          rewardXp: dc.integer('rewardXp'),
          rewardCoins: dc.integer('rewardCoins'),
          consumesLives: dc.boolean('consumesLives'),
        ),
        quiz: QuizPolicy(
          shuffleOptions: quiz.boolean('shuffleOptions'),
          hintEnabled: quiz.boolean('hintEnabled'),
          skipEnabled: quiz.boolean('skipEnabled'),
        ),
        onboarding: OnboardingPolicy(
          startingCoins: ob.integer('startingCoins'),
          defaultNickname: ob.str('defaultNickname'),
          avatarIds: List.unmodifiable(avatars),
        ),
        calendar: calendar,
      ),
    );
  }

  static ReviewInfo _parseReview(Object? raw, String path) {
    if (raw == null) return const ReviewInfo(status: 'unknown');
    final r = _Obj(_asMap(raw, '$path.review'), '$path.review');
    return ReviewInfo(
      status: r.optStr('status') ?? 'unknown',
      notes: r.optStr('notes'),
      sources: r.optStrList('sources'),
    );
  }

  static int _compareVersions(String a, String b) {
    List<int> parts(String v) =>
        v.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    final pa = parts(a), pb = parts(b);
    for (var i = 0; i < 3; i++) {
      final x = i < pa.length ? pa[i] : 0;
      final y = i < pb.length ? pb[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }
}

String? _nonEmpty(String? s) => (s == null || s.trim().isEmpty) ? null : s;

Map<String, Object?> _asMap(Object? raw, String path) {
  if (raw is Map<String, Object?>) return raw;
  if (raw is Map) return raw.cast<String, Object?>();
  throw ContentLoadException('$path: expected a JSON object');
}

List<Object?> _asList(Object? raw, String path) {
  if (raw is List) return raw.cast<Object?>();
  throw ContentLoadException('$path: expected a JSON array');
}

/// Typed accessor for a JSON object; failures are fatal with a precise path.
class _Obj {
  _Obj(this.raw, this.path);
  final Map<String, Object?> raw;
  final String path;

  Never _fail(String key, String expected) => throw ContentLoadException(
    '$path: field "$key" missing or not $expected',
  );

  String str(String key) {
    final v = raw[key];
    if (v is String && v.trim().isNotEmpty) return v;
    _fail(key, 'a non-empty string');
  }

  String? optStr(String key) {
    final v = raw[key];
    if (v == null) return null;
    if (v is String) return v;
    _fail(key, 'a string');
  }

  int integer(String key) {
    final v = raw[key];
    if (v is int) return v;
    _fail(key, 'an integer');
  }

  int? optInt(String key) {
    final v = raw[key];
    if (v == null) return null;
    if (v is int) return v;
    _fail(key, 'an integer');
  }

  bool boolean(String key) {
    final v = raw[key];
    if (v is bool) return v;
    _fail(key, 'a boolean');
  }

  _Obj obj(String key) {
    final v = raw[key];
    if (v is Map) return _Obj(v.cast<String, Object?>(), '$path.$key');
    _fail(key, 'an object');
  }

  List<Object?> list(String key) {
    final v = raw[key];
    if (v is List) return v.cast<Object?>();
    _fail(key, 'an array');
  }

  List<String> strList(String key) {
    final l = list(key);
    if (l.every((e) => e is String)) return List.unmodifiable(l.cast<String>());
    _fail(key, 'an array of strings');
  }

  List<String> optStrList(String key) =>
      raw[key] == null ? const [] : strList(key);

  List<int> intList(String key) {
    final l = list(key);
    if (l.every((e) => e is int)) return l.cast<int>().toList();
    _fail(key, 'an array of integers');
  }
}
