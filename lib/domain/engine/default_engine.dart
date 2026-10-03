// Pure Dart. Default implementation of the EduQuestEngine facade on top of
// the [GameStore] port. Topic-agnostic: every number comes from GameConfig,
// every question type is resolved via the QuestionTypeRegistry.
import '../achievements/achievement_evaluator.dart';
import '../config/game_config.dart';
import '../daily/daily_challenge_generator.dart';
import '../ids/id_generator.dart';
import '../lives/lives_engine.dart';
import '../models/content.dart';
import '../ports/game_store.dart';
import '../profile/nickname.dart';
import '../progression/progression_service.dart';
import '../quiz/question_types.dart';
import '../quiz/scoring.dart';
import '../rewards/reward_calculator.dart';
import '../streak/streak_engine.dart';
import '../time/clock.dart';
import '../util/deterministic_random.dart';
import 'engine_api.dart';
import 'session_result_codec.dart';

/// Ledger source types.
abstract final class LedgerSource {
  static const levelCompletion = 'level_completion';
  static const dailyChallenge = 'daily_challenge';
  static const streakMilestone = 'streak_milestone';
  static const achievement = 'achievement';
  static const livesRefill = 'lives_refill';
}

class DefaultEduQuestEngine implements EduQuestEngine {
  DefaultEduQuestEngine({
    required this.config,
    required this.content,
    required GameStore store,
    required Clock clock,
    required IdGenerator ids,
    this.engineVersion = '1.0.0',
    QuestionTypeRegistry? registry,
  }) : _store = store,
       _clock = clock,
       _ids = ids,
       _registry = registry ?? QuestionTypeRegistry.defaults(),
       _livesEngine = LivesEngine(
         config.policy.lives,
         enabled: config.features.livesEnabled,
       ),
       _streakEngine = StreakEngine(config.policy.streak),
       _progression = ProgressionService(config.policy.progression),
       _scorer = ScoreService(
         stars: config.policy.stars,
         pass: config.policy.pass,
       ),
       _rewards = RewardCalculator(config.policy.rewards),
       _levelsById = {for (final l in content.levels) l.id: l},
       _chaptersById = {for (final c in content.chapters) c.id: c};

  @override
  final GameConfig config;
  @override
  final ContentPack content;
  final String engineVersion;

  final GameStore _store;
  final Clock _clock;
  final IdGenerator _ids;
  final QuestionTypeRegistry _registry;
  final LivesEngine _livesEngine;
  final StreakEngine _streakEngine;
  final ProgressionService _progression;
  final ScoreService _scorer;
  final RewardCalculator _rewards;
  final Map<String, Level> _levelsById;
  final Map<String, Chapter> _chaptersById;
  static const _achievementEvaluator = AchievementEvaluator();
  static const _dailyGenerator = DailyChallengeGenerator();
  static const _dailyTitle = 'Tantangan Harian';

  GameplayPolicy get _policy => config.policy;
  FeatureFlags get _features => config.features;
  String get _gameId => config.gameId;

  // -------------------------------------------------------------------------
  // Internal helpers (all run inside a store transaction)
  // -------------------------------------------------------------------------

  PlayerRecord _defaultPlayer(DateTime now) => PlayerRecord(
    nickname: _policy.onboarding.defaultNickname,
    avatarId: _policy.onboarding.avatarIds.first,
    totalXp: 0,
    coins: _policy.onboarding.startingCoins,
    totalCorrectAnswers: 0,
    dailyChallengesCompleted: 0,
    onboardedAt: null,
    createdAt: now,
    updatedAt: now,
  );

  Future<PlayerRecord> _player(GameStoreTx tx, DateTime now) async =>
      await tx.getPlayer() ?? _defaultPlayer(now);

  /// Applies lazy regeneration and persists it (also advances the
  /// last-known wall clock; never moves it backwards).
  Future<LivesSnapshot> _refreshLives(GameStoreTx tx, DateTime now) async {
    final stored = await tx.getLives() ?? _livesEngine.initial(now);
    final snap = _livesEngine.refresh(stored, now);
    if (_features.livesEnabled) await tx.putLives(snap.state);
    return snap;
  }

  LivesView _livesView(LivesSnapshot snap, int coins) {
    final p = _policy.lives;
    if (!_features.livesEnabled) {
      return LivesView(
        enabled: false,
        current: p.maxLives,
        max: p.maxLives,
        secondsToNextLife: null,
        refillCostCoins: null,
        canAffordRefill: false,
        clockRollbackDetected: false,
      );
    }
    final cost = p.refillCostCoins;
    return LivesView(
      enabled: true,
      current: snap.state.current,
      max: p.maxLives,
      secondsToNextLife: snap.secondsToNextLife,
      refillCostCoins: cost,
      canAffordRefill:
          cost != null && coins >= cost && snap.state.current < p.maxLives,
      clockRollbackDetected: snap.rollbackDetected,
    );
  }

  Future<LivesView> _currentLivesView(GameStoreTx tx, DateTime now) async {
    final snap = await _refreshLives(tx, now);
    final player = await _player(tx, now);
    return _livesView(snap, player.coins);
  }

  bool _isUnlocked(Level l, Map<String, LevelProgressRecord> prog) {
    final own = prog[l.id];
    if (own != null && (own.isUnlocked || own.isCompleted)) return true;
    final req = l.unlockRequirement;
    if (req == null) return true;
    return prog[req]?.isCompleted ?? false;
  }

  LevelNode _node(Level l, Map<String, LevelProgressRecord> prog) {
    final own = prog[l.id];
    final status = (own?.isCompleted ?? false)
        ? LevelStatus.completed
        : _isUnlocked(l, prog)
        ? LevelStatus.unlocked
        : LevelStatus.locked;
    final req = l.unlockRequirement;
    return LevelNode(
      level: l,
      status: status,
      stars: own?.stars ?? 0,
      block: content.blockedLevels[l.id],
      requiredLevelTitle: req == null ? null : _levelsById[req]?.title,
    );
  }

  ChapterView _chapterView(
    Chapter c,
    int chapterIndex,
    Map<String, LevelProgressRecord> prog,
  ) {
    final nodes = [
      for (final l in content.levels)
        if (l.chapterId == c.id) _node(l, prog),
    ];
    return ChapterView(
      chapter: c,
      levels: nodes,
      completedCount: nodes
          .where((n) => n.status == LevelStatus.completed)
          .length,
      isUnlocked:
          chapterIndex == 0 || nodes.any((n) => n.status != LevelStatus.locked),
    );
  }

  AchievementMetrics _metrics(
    PlayerRecord p,
    Map<String, LevelProgressRecord> prog,
    StreakState streak,
  ) {
    final records = [for (final l in content.levels) ?prog[l.id]];
    return AchievementMetrics(
      levelsCompleted: records.where((r) => r.isCompleted).length,
      perfectLevels: records.where((r) => r.isPerfect).length,
      correctAnswers: p.totalCorrectAnswers,
      longestStreak: streak.longest,
      dailyChallengesCompleted: p.dailyChallengesCompleted,
      totalXp: p.totalXp,
    );
  }

  Future<Set<String>> _claimedIds(GameStoreTx tx) async => {
    for (final r in (await tx.allAchievements()).values)
      if (r.claimed) r.achievementId,
  };

  StreakView _streakView(StreakState s, String todayKey) => StreakView(
    enabled: _features.streakEnabled,
    current: _features.streakEnabled
        ? _streakEngine.displayCurrent(s, todayKey)
        : 0,
    longest: s.longest,
    completedToday:
        _features.streakEnabled && _streakEngine.completedToday(s, todayKey),
  );

  String _dailyKey(String dateKey) => '$_gameId:daily_challenge:$dateKey';

  Future<bool> _dailyDone(GameStoreTx tx, String dateKey) async {
    final rec = await tx.getDaily(dateKey);
    if (rec != null && rec.isCompleted) return true;
    return await tx.ledgerByKey(_dailyKey(dateKey)) != null;
  }

  List<String> _optionOrderFor(String sessionId, ChoiceQuestion q) {
    final ids = q.options.map((o) => o.id).toList();
    if (!_policy.quiz.shuffleOptions) return ids;
    return DeterministicRandom.fromString('$sessionId|${q.id}').shuffled(ids);
  }

  ChoiceQuestion _ordered(ChoiceQuestion q, List<String>? order) {
    if (order == null) return q;
    final byId = {for (final o in q.options) o.id: o};
    final opts = [
      for (final id in order) ?byId[id],
      for (final o in q.options)
        if (!order.contains(o.id)) o,
    ];
    return ChoiceQuestion(
      id: q.id,
      type: q.type,
      review: q.review,
      prompt: q.prompt,
      options: List.unmodifiable(opts),
      correctOptionId: q.correctOptionId,
      explanation: q.explanation,
      image: q.image,
    );
  }

  int get _xpPerCorrect =>
      _features.xpEnabled ? _policy.rewards.xpPerCorrectAnswer : 0;

  AnswerFeedback _feedback(
    AnswerRecord a,
    ChoiceQuestion q,
    LivesView lives,
    bool isLast,
  ) => AnswerFeedback(
    questionId: a.questionId,
    selectedOptionId: a.selectedOptionId,
    correctOptionId: q.correctOptionId,
    isCorrect: a.isCorrect,
    explanation: q.explanation,
    xpPreview: a.isCorrect ? _xpPerCorrect : 0,
    livesLost: a.livesLost,
    livesAfter: lives,
    outOfLives: a.outOfLives,
    isLastQuestion: isLast,
  );

  QuizSessionView _sessionView(
    SessionRecord s,
    List<AnswerRecord> answers,
    LivesView lives,
  ) {
    final questions = <ChoiceQuestion>[];
    for (final qid in s.questionIds) {
      final q = content.questions[qid];
      if (q is ChoiceQuestion) questions.add(_ordered(q, s.optionOrder[qid]));
    }
    final byId = {for (final q in questions) q.id: q};
    final answered = <String, AnswerFeedback>{};
    for (final (i, a) in answers.indexed) {
      final q = byId[a.questionId];
      if (q == null) continue;
      answered[a.questionId] = _feedback(
        a,
        q,
        lives,
        i + 1 >= s.questionIds.length,
      );
    }
    return QuizSessionView(
      sessionId: s.sessionId,
      kind: s.kind,
      levelId: s.levelId,
      title: s.kind == SessionKind.level
          ? (_levelsById[s.levelId]?.title ?? '')
          : _dailyTitle,
      questions: questions,
      answered: answered,
      lives: lives,
      dateKey: s.dateKey,
    );
  }

  Future<void> _abandonStale(
    GameStoreTx tx,
    bool Function(SessionRecord s) match,
  ) async {
    for (final s in await tx.sessionsWithStatus(SessionStatus.inProgress)) {
      if (match(s)) {
        await tx.putSession(s.copyWith(status: SessionStatus.abandoned));
      }
    }
  }

  LedgerEntry _ledger(
    String key,
    String sourceType,
    String sourceId,
    int xp,
    int coins,
    DateTime now,
  ) => LedgerEntry(
    transactionId: _ids.newId(),
    idempotencyKey: key,
    sourceType: sourceType,
    sourceId: sourceId,
    xpAmount: xp,
    coinAmount: coins,
    createdAt: now,
  );

  Level _requireLevel(String levelId) =>
      _levelsById[levelId] ?? (throw StateError('Unknown level "$levelId"'));

  // -------------------------------------------------------------------------
  // Player
  // -------------------------------------------------------------------------

  @override
  Future<bool> hasPlayer() => _store.transaction(
    (tx) async => (await tx.getPlayer())?.onboardedAt != null,
  );

  String _validAvatar(String avatarId) {
    final ids = _policy.onboarding.avatarIds;
    return ids.contains(avatarId) ? avatarId : ids.first;
  }

  @override
  Future<void> completeOnboarding({
    required String nickname,
    required String avatarId,
  }) async {
    final name = normalizeNickname(
      nickname,
      defaultNickname: _policy.onboarding.defaultNickname,
    );
    final avatar = _validAvatar(avatarId);
    await _store.transaction((tx) async {
      final now = _clock.now();
      final p = await _player(tx, now);
      await tx.putPlayer(
        p.copyWith(
          nickname: name,
          avatarId: avatar,
          onboardedAt: p.onboardedAt ?? now,
          updatedAt: now,
        ),
      );
      if (await tx.getLives() == null && _features.livesEnabled) {
        await tx.putLives(_livesEngine.initial(now));
      }
    });
  }

  @override
  Future<void> updateProfile({
    required String nickname,
    required String avatarId,
  }) async {
    final name = normalizeNickname(
      nickname,
      defaultNickname: _policy.onboarding.defaultNickname,
    );
    final avatar = _validAvatar(avatarId);
    await _store.transaction((tx) async {
      final now = _clock.now();
      final p = await _player(tx, now);
      await tx.putPlayer(
        p.copyWith(
          nickname: name,
          avatarId: avatar,
          onboardedAt: p.onboardedAt ?? now,
          updatedAt: now,
        ),
      );
    });
  }

  PlayerProfile _profile(PlayerRecord p) => PlayerProfile(
    nickname: p.nickname,
    avatarId: p.avatarId,
    totalXp: p.totalXp,
    coins: p.coins,
  );

  @override
  Future<ProfileSummary> loadProfile() => _store.transaction((tx) async {
    final now = _clock.now();
    final p = await _player(tx, now);
    final prog = await tx.allLevelProgress();
    final streak = await tx.getStreak() ?? StreakState.empty;
    final records = [for (final l in content.levels) ?prog[l.id]];
    return ProfileSummary(
      profile: _profile(p),
      playerLevel: _progression.infoFor(p.totalXp),
      levelsCompleted: records.where((r) => r.isCompleted).length,
      totalLevels: content.levels.length,
      totalStars: records.fold(0, (s, r) => s + r.stars),
      longestStreak: streak.longest,
      currentStreak: _features.streakEnabled
          ? _streakEngine.displayCurrent(streak, dateKeyOf(now))
          : 0,
      availableAvatarIds: _policy.onboarding.avatarIds,
    );
  });

  // -------------------------------------------------------------------------
  // Navigation read models
  // -------------------------------------------------------------------------

  @override
  Future<HomeSummary> loadHome() => _store.transaction((tx) async {
    final now = _clock.now();
    final today = dateKeyOf(now);
    final p = await _player(tx, now);
    final prog = await tx.allLevelProgress();
    final snap = await _refreshLives(tx, now);
    final streak = await tx.getStreak() ?? StreakState.empty;
    final nodes = [for (final l in content.levels) _node(l, prog)];
    final completed = nodes
        .where((n) => n.status == LevelStatus.completed)
        .length;
    LevelNode? continueLevel;
    for (final n in nodes) {
      if (n.status == LevelStatus.unlocked && n.block == null) {
        continueLevel = n;
        break;
      }
    }
    final dailyAvailable =
        _features.dailyChallengeEnabled &&
        !(await _dailyDone(tx, today)) &&
        _dailyGenerator.eligibleQuestionIds(content).isNotEmpty;
    var claimable = 0;
    if (_features.achievementEnabled) {
      final views = _achievementEvaluator.evaluateAll(
        content.achievements,
        _metrics(p, prog, streak),
        await _claimedIds(tx),
      );
      claimable = views
          .where((v) => v.state == AchievementState.claimable)
          .length;
    }
    return HomeSummary(
      appName: config.appName,
      currencyName: config.currencyName,
      profile: _profile(p),
      playerLevel: _progression.infoFor(p.totalXp),
      lives: _livesView(snap, p.coins),
      streak: _streakView(streak, today),
      continueLevel: continueLevel,
      allLevelsCompleted: nodes.isNotEmpty && completed == nodes.length,
      overallProgress: nodes.isEmpty ? 0 : completed / nodes.length,
      dailyChallengeAvailable: dailyAvailable,
      claimableAchievements: claimable,
      features: _features,
      policyIsProvisional: _policy.isProvisional,
    );
  });

  @override
  Future<List<ChapterView>> loadChapters() => _store.transaction((tx) async {
    final prog = await tx.allLevelProgress();
    return [
      for (final (i, c) in content.chapters.indexed) _chapterView(c, i, prog),
    ];
  });

  @override
  Future<ChapterView> loadChapter(String chapterId) =>
      _store.transaction((tx) async {
        final index = content.chapters.indexWhere((c) => c.id == chapterId);
        if (index < 0) throw StateError('Unknown chapter "$chapterId"');
        final prog = await tx.allLevelProgress();
        return _chapterView(content.chapters[index], index, prog);
      });

  @override
  Future<LevelNode> loadLevel(String levelId) async {
    final level = _requireLevel(levelId);
    return _store.transaction(
      (tx) async => _node(level, await tx.allLevelProgress()),
    );
  }

  @override
  Future<LessonView> loadLesson(String levelId) async {
    final level = _requireLevel(levelId);
    final lesson = content.lessons[level.lessonId];
    final chapter = _chaptersById[level.chapterId];
    if (lesson == null || chapter == null) {
      throw StateError('Level "$levelId" has a missing lesson or chapter');
    }
    return _store.transaction((tx) async {
      final lives = await _currentLivesView(tx, _clock.now());
      return LessonView(
        level: level,
        chapter: chapter,
        lesson: lesson,
        levelBlock: content.blockedLevels[levelId],
        lives: lives,
      );
    });
  }

  // -------------------------------------------------------------------------
  // Sessions
  // -------------------------------------------------------------------------

  @override
  Future<StartQuizResult> startLevelQuiz(String levelId) async {
    final level = _requireLevel(levelId);
    return _store.transaction((tx) async {
      final block = content.blockedLevels[levelId];
      if (block != null) return QuizBlockedContent(block);
      // Defensive: a registered handler might produce a Question subtype the
      // choice-based session flow cannot play. Block instead of skipping.
      final notPlayable = level.questionIds.where(
        (id) => content.questions[id] is! ChoiceQuestion,
      );
      if (notPlayable.isNotEmpty) {
        return QuizBlockedContent(
          LevelBlock(
            code: 'unsupported_question_type',
            message: 'Soal ${notPlayable.join(', ')} belum dapat dimainkan.',
          ),
        );
      }
      final prog = await tx.allLevelProgress();
      if (!_isUnlocked(level, prog)) {
        final req = level.unlockRequirement;
        return QuizBlockedLocked(
          requiredLevelTitle: req == null ? null : _levelsById[req]?.title,
        );
      }
      final now = _clock.now();
      final lives = await _currentLivesView(tx, now);
      if (lives.enabled && lives.current <= 0) {
        return QuizBlockedNoLives(lives);
      }
      await _abandonStale(
        tx,
        (s) => s.kind == SessionKind.level && s.levelId == levelId,
      );
      final sessionId = _ids.newId();
      final session = SessionRecord(
        sessionId: sessionId,
        kind: SessionKind.level,
        levelId: levelId,
        dateKey: dateKeyOf(now),
        questionIds: level.questionIds,
        optionOrder: {
          for (final qid in level.questionIds)
            qid: _optionOrderFor(
              sessionId,
              content.questions[qid]! as ChoiceQuestion,
            ),
        },
        status: SessionStatus.inProgress,
        startedAt: now,
        contentVersion: content.contentVersion,
      );
      await tx.putSession(session);
      return QuizStarted(_sessionView(session, const [], lives));
    });
  }

  @override
  Future<StartQuizResult> startDailyChallenge() =>
      _store.transaction((tx) async {
        if (!_features.dailyChallengeEnabled) {
          return const QuizBlockedFeatureDisabled();
        }
        final now = _clock.now();
        final dateKey = dateKeyOf(now);
        if (await _dailyDone(tx, dateKey)) return const QuizBlockedDailyDone();
        final lives = await _currentLivesView(tx, now);
        if (_policy.dailyChallenge.consumesLives &&
            lives.enabled &&
            lives.current <= 0) {
          return QuizBlockedNoLives(lives);
        }
        final picks = _dailyGenerator.pick(
          gameId: _gameId,
          dateKey: dateKey,
          pack: content,
          count: _policy.dailyChallenge.questionCount,
        );
        if (picks.isEmpty) {
          return const QuizBlockedContent(
            LevelBlock(
              code: 'no_questions',
              message: 'Belum ada soal yang bisa dimainkan.',
            ),
          );
        }
        await _abandonStale(tx, (s) => s.kind == SessionKind.dailyChallenge);
        final sessionId = _ids.newId();
        final session = SessionRecord(
          sessionId: sessionId,
          kind: SessionKind.dailyChallenge,
          levelId: null,
          dateKey: dateKey,
          questionIds: picks,
          optionOrder: {
            for (final qid in picks)
              qid: _optionOrderFor(
                sessionId,
                content.questions[qid]! as ChoiceQuestion,
              ),
          },
          status: SessionStatus.inProgress,
          startedAt: now,
          contentVersion: content.contentVersion,
        );
        await tx.putSession(session);
        await tx.putDaily(
          DailyChallengeRecord(
            dateKey: dateKey,
            sessionId: sessionId,
            seed: DailyChallengeGenerator.seedFor(_gameId, dateKey),
            totalQuestions: picks.length,
            score: 0,
            isCompleted: false,
            rewardClaimed: false,
          ),
        );
        return QuizStarted(_sessionView(session, const [], lives));
      });

  @override
  Future<QuizSessionView?> loadSession(String sessionId) =>
      _store.transaction((tx) async {
        final s = await tx.getSession(sessionId);
        if (s == null) return null;
        final lives = await _currentLivesView(tx, _clock.now());
        return _sessionView(s, await tx.answersFor(sessionId), lives);
      });

  @override
  Future<AnswerFeedback> submitAnswer({
    required String sessionId,
    required String questionId,
    required String optionId,
  }) => _store.transaction((tx) async {
    final s = await tx.getSession(sessionId);
    if (s == null) throw StateError('Unknown session "$sessionId"');
    if (!s.questionIds.contains(questionId)) {
      throw ArgumentError.value(questionId, 'questionId', 'not in session');
    }
    final q = content.questions[questionId];
    if (q is! ChoiceQuestion) {
      throw StateError('Question "$questionId" is not playable');
    }
    final now = _clock.now();
    final total = s.questionIds.length;

    final existing = await tx.getAnswer(sessionId, questionId);
    if (existing != null) {
      final answered = (await tx.answersFor(sessionId)).length;
      return _feedback(
        existing,
        q,
        await _currentLivesView(tx, now),
        answered >= total,
      );
    }
    if (s.status != SessionStatus.inProgress) {
      throw StateError('Session "$sessionId" is not in progress');
    }
    if (!q.options.any((o) => o.id == optionId)) {
      throw ArgumentError.value(optionId, 'optionId', 'not an option');
    }
    final handler = _registry.handlerFor(q.type);
    if (handler == null) throw StateError('No handler for "${q.type}"');
    final isCorrect = handler.isCorrect(q, optionId);

    final answeredBefore = (await tx.answersFor(sessionId)).length;
    final isFinalAnswer = answeredBefore + 1 >= total;
    var snap = await _refreshLives(tx, now);
    final consumes =
        _features.livesEnabled &&
        (s.kind == SessionKind.level || _policy.dailyChallenge.consumesLives);
    var livesLost = 0;
    var outOfLives = false;
    if (!isCorrect && consumes && snap.state.current > 0) {
      final next = _livesEngine.loseOne(snap.state, now);
      await tx.putLives(next);
      snap = _livesEngine.refresh(next, now);
      livesLost = 1;
      // Losing the last life on the final question does not void an attempt
      // whose questions are all answered: it is still scored on completion.
      if (next.current == 0 &&
          !isFinalAnswer &&
          _policy.lives.outOfLivesBehavior == OutOfLivesBehavior.endSession) {
        outOfLives = true;
      }
    }
    final record = AnswerRecord(
      sessionId: sessionId,
      questionId: questionId,
      selectedOptionId: optionId,
      isCorrect: isCorrect,
      livesLost: livesLost,
      outOfLives: outOfLives,
      answeredAt: now,
    );
    await tx.insertAnswer(record);
    if (outOfLives) {
      await tx.putSession(s.copyWith(status: SessionStatus.abandoned));
    }
    final answered = (await tx.answersFor(sessionId)).length;
    final player = await _player(tx, now);
    return _feedback(
      record,
      q,
      _livesView(snap, player.coins),
      answered >= total,
    );
  });

  @override
  Future<SessionResult> completeSession(
    String sessionId,
  ) => _store.transaction((tx) async {
    final s = await tx.getSession(sessionId);
    if (s == null) throw StateError('Unknown session "$sessionId"');
    final stored = s.resultJson;
    if (stored != null) {
      return SessionResultCodec.decode(
        stored,
        achievements: content.achievements,
        alreadyApplied: true,
      );
    }
    if (s.status == SessionStatus.abandoned) {
      throw StateError('Session "$sessionId" was abandoned');
    }
    final answers = await tx.answersFor(sessionId);
    if (answers.length < s.questionIds.length) {
      throw StateError('Session "$sessionId" has unanswered questions');
    }

    final now = _clock.now();
    final today = dateKeyOf(now);
    final player = await _player(tx, now);
    final prog = await tx.allLevelProgress();
    final streakBefore = await tx.getStreak() ?? StreakState.empty;
    final claimed = await _claimedIds(tx);
    final metricsBefore = _metrics(player, prog, streakBefore);
    final levelBefore = _progression.infoFor(player.totalXp);

    final correct = answers.where((a) => a.isCorrect).length;
    final total = s.questionIds.length;
    final score = _scorer.score(correct: correct, total: total);

    RewardLine gate(RewardLine l) => _features.xpEnabled
        ? l
        : RewardLine(label: l.label, xp: 0, coins: l.coins);

    final lines = <RewardLine>[];
    var isReplay = false;
    var alreadyApplied = false;
    String? nextLevelId;
    var nextLevelUnlocked = false;
    var dailyCompletedDelta = 0;
    var title = _dailyTitle;
    final newProg = Map.of(prog);

    if (s.kind == SessionKind.level) {
      final key = '$_gameId:$sessionId:${LedgerSource.levelCompletion}';
      if (await tx.ledgerByKey(key) != null) {
        throw StateError('Ledger has $key but session has no result');
      }
      final level = _requireLevel(s.levelId!);
      title = level.title;
      final before = prog[level.id] ?? LevelProgressRecord.empty(level.id);
      isReplay = before.isCompleted;
      final reward = _rewards.levelReward(
        level: level,
        score: score,
        isReplay: isReplay,
      );
      final levelLines = reward.lines.map(gate).toList();
      lines.addAll(levelLines);

      final updated = LevelProgressRecord(
        levelId: level.id,
        bestCorrect: correct > before.bestCorrect
            ? correct
            : before.bestCorrect,
        totalQuestions: total,
        stars: score.stars > before.stars ? score.stars : before.stars,
        isUnlocked: true,
        isCompleted: before.isCompleted || score.passed,
        attempts: before.attempts + 1,
        firstCompletedAt:
            before.firstCompletedAt ?? (score.passed ? now : null),
        lastPlayedAt: now,
      );
      await tx.putLevelProgress(updated);
      newProg[level.id] = updated;

      if (score.passed) {
        for (final other in content.levels) {
          if (other.unlockRequirement != level.id) continue;
          final r = newProg[other.id] ?? LevelProgressRecord.empty(other.id);
          if (r.isUnlocked) continue;
          final unlocked = LevelProgressRecord(
            levelId: r.levelId,
            bestCorrect: r.bestCorrect,
            totalQuestions: r.totalQuestions,
            stars: r.stars,
            isUnlocked: true,
            isCompleted: r.isCompleted,
            attempts: r.attempts,
            firstCompletedAt: r.firstCompletedAt,
            lastPlayedAt: r.lastPlayedAt,
          );
          await tx.putLevelProgress(unlocked);
          newProg[other.id] = unlocked;
        }
      }
      // Prefer the level this one unlocks; fall back to content order.
      final idx = content.levels.indexWhere((l) => l.id == level.id);
      final next =
          content.levels
              .where((l) => l.unlockRequirement == level.id)
              .firstOrNull ??
          (idx >= 0 && idx + 1 < content.levels.length
              ? content.levels[idx + 1]
              : null);
      if (next != null) {
        nextLevelId = next.id;
        nextLevelUnlocked = _isUnlocked(next, newProg);
      }

      await tx.insertLedger(
        _ledger(
          key,
          LedgerSource.levelCompletion,
          level.id,
          levelLines.fold(0, (a, l) => a + l.xp),
          levelLines.fold(0, (a, l) => a + l.coins),
          now,
        ),
      );
    } else {
      final dateKey = s.dateKey ?? today;
      final key = _dailyKey(dateKey);
      if (await tx.ledgerByKey(key) != null) {
        // Another session already claimed this date's reward.
        alreadyApplied = true;
      } else {
        final dc = _policy.dailyChallenge;
        final line = gate(
          RewardLine(
            label: RewardLabels.dailyChallenge,
            xp: dc.rewardXp,
            coins: dc.rewardCoins,
          ),
        );
        lines.add(line);
        await tx.insertLedger(
          _ledger(
            key,
            LedgerSource.dailyChallenge,
            dateKey,
            line.xp,
            line.coins,
            now,
          ),
        );
        dailyCompletedDelta = 1;
      }
      final rec = await tx.getDaily(dateKey);
      await tx.putDaily(
        DailyChallengeRecord(
          dateKey: dateKey,
          sessionId: sessionId,
          seed: rec?.seed ?? DailyChallengeGenerator.seedFor(_gameId, dateKey),
          totalQuestions: total,
          score: correct,
          isCompleted: true,
          rewardClaimed: true,
          completedAt: now,
        ),
      );
    }

    // Streak: a passed level counts for the COMPLETION calendar date.
    var streakAfter = streakBefore;
    if (_features.streakEnabled &&
        s.kind == SessionKind.level &&
        score.passed) {
      final upd = _streakEngine.recordActivity(streakBefore, today);
      if (upd.changed) {
        streakAfter = upd.state;
        await tx.putStreak(streakAfter);
      }
      for (final m in upd.reachedMilestones) {
        final key = StreakEngine.milestoneKey(
          _gameId,
          streakAfter.runStartDateKey ?? today,
          m.days,
        );
        if (await tx.ledgerByKey(key) != null) continue;
        final line = gate(
          RewardLine(
            label: RewardLabels.streak(m.days),
            xp: m.rewardXp,
            coins: m.rewardCoins,
          ),
        );
        lines.add(line);
        await tx.insertLedger(
          _ledger(
            key,
            LedgerSource.streakMilestone,
            '${m.days}',
            line.xp,
            line.coins,
            now,
          ),
        );
      }
    }

    final totalXp = lines.fold(0, (a, l) => a + l.xp);
    final totalCoins = lines.fold(0, (a, l) => a + l.coins);
    final playerAfter = player.copyWith(
      totalXp: player.totalXp + totalXp,
      coins: player.coins + totalCoins,
      totalCorrectAnswers: player.totalCorrectAnswers + correct,
      dailyChallengesCompleted:
          player.dailyChallengesCompleted + dailyCompletedDelta,
      updatedAt: now,
    );
    await tx.putPlayer(playerAfter);

    final newlyClaimable = _features.achievementEnabled
        ? _achievementEvaluator.newlyClaimable(
            content.achievements,
            metricsBefore,
            _metrics(playerAfter, newProg, streakAfter),
            claimed,
          )
        : const <AchievementView>[];

    final result = SessionResult(
      sessionId: sessionId,
      kind: s.kind,
      levelId: s.levelId,
      title: title,
      correct: correct,
      total: total,
      stars: score.stars,
      passed: score.passed,
      isReplay: isReplay,
      totalXp: totalXp,
      totalCoins: totalCoins,
      lines: lines,
      playerLevelBefore: levelBefore,
      playerLevelAfter: _progression.infoFor(playerAfter.totalXp),
      nextLevelId: nextLevelId,
      nextLevelUnlocked: nextLevelUnlocked,
      newlyClaimableAchievements: newlyClaimable,
      streak: _streakView(streakAfter, today),
      alreadyApplied: alreadyApplied,
    );
    await tx.putSession(
      s.copyWith(
        status: SessionStatus.completed,
        completedAt: now,
        resultJson: SessionResultCodec.encode(result),
      ),
    );
    return result;
  });

  @override
  Future<void> abandonSession(String sessionId) =>
      _store.transaction((tx) async {
        final s = await tx.getSession(sessionId);
        if (s == null || s.status != SessionStatus.inProgress) return;
        await tx.putSession(s.copyWith(status: SessionStatus.abandoned));
      });

  // -------------------------------------------------------------------------
  // Lives
  // -------------------------------------------------------------------------

  @override
  Future<LivesView> loadLives() =>
      _store.transaction((tx) => _currentLivesView(tx, _clock.now()));

  @override
  Future<RefillResult> refillLivesWithCoins() => _store.transaction((tx) async {
    final cost = _policy.lives.refillCostCoins;
    if (!_features.livesEnabled || cost == null) {
      return const RefillNotAvailable();
    }
    final now = _clock.now();
    final snap = await _refreshLives(tx, now);
    if (snap.state.current >= _policy.lives.maxLives) {
      return const RefillNotAvailable();
    }
    final player = await _player(tx, now);
    if (player.coins < cost) return const RefillInsufficientCoins();
    await tx.insertLedger(
      _ledger(
        '$_gameId:${LedgerSource.livesRefill}:${_ids.newId()}',
        LedgerSource.livesRefill,
        'lives',
        0,
        -cost,
        now,
      ),
    );
    final updated = player.copyWith(coins: player.coins - cost, updatedAt: now);
    await tx.putPlayer(updated);
    final refilled = _livesEngine.refillToMax(snap.state);
    await tx.putLives(refilled);
    return RefillSucceeded(
      _livesView(_livesEngine.refresh(refilled, now), updated.coins),
    );
  });

  // -------------------------------------------------------------------------
  // Daily challenge
  // -------------------------------------------------------------------------

  @override
  Future<DailyChallengeStatus> loadDailyChallenge() => _store.transaction((
    tx,
  ) async {
    final now = _clock.now();
    final dateKey = dateKeyOf(now);
    final dc = _policy.dailyChallenge;
    final eligible = _dailyGenerator.eligibleQuestionIds(content).length;
    return DailyChallengeStatus(
      enabled: _features.dailyChallengeEnabled,
      dateKey: dateKey,
      questionCount: eligible < dc.questionCount ? eligible : dc.questionCount,
      rewardXp: _features.xpEnabled ? dc.rewardXp : 0,
      rewardCoins: dc.rewardCoins,
      completedToday: await _dailyDone(tx, dateKey),
      secondsUntilReset: secondsUntilNextLocalMidnight(now),
    );
  });

  // -------------------------------------------------------------------------
  // Achievements
  // -------------------------------------------------------------------------

  @override
  Future<List<AchievementView>> loadAchievements() =>
      _store.transaction((tx) async {
        if (!_features.achievementEnabled) return const [];
        final now = _clock.now();
        final p = await _player(tx, now);
        final prog = await tx.allLevelProgress();
        final streak = await tx.getStreak() ?? StreakState.empty;
        return _achievementEvaluator.evaluateAll(
          content.achievements,
          _metrics(p, prog, streak),
          await _claimedIds(tx),
        );
      });

  @override
  Future<ClaimResult> claimAchievement(String achievementId) =>
      _store.transaction((tx) async {
        if (!_features.achievementEnabled) return const ClaimNotEligible();
        AchievementDef? def;
        for (final d in content.achievements) {
          if (d.id == achievementId) def = d;
        }
        if (def == null) return const ClaimNotEligible();
        final key = '$_gameId:${LedgerSource.achievement}:$achievementId';
        final records = await tx.allAchievements();
        if (await tx.ledgerByKey(key) != null ||
            (records[achievementId]?.claimed ?? false)) {
          return const ClaimAlreadyClaimed();
        }
        final now = _clock.now();
        final p = await _player(tx, now);
        final metrics = _metrics(
          p,
          await tx.allLevelProgress(),
          await tx.getStreak() ?? StreakState.empty,
        );
        if (metrics.valueFor(def.criteriaType) < def.targetCount) {
          return const ClaimNotEligible();
        }
        final xp = _features.xpEnabled ? def.rewardXp : 0;
        await tx.insertLedger(
          _ledger(
            key,
            LedgerSource.achievement,
            achievementId,
            xp,
            def.rewardCoins,
            now,
          ),
        );
        await tx.putPlayer(
          p.copyWith(
            totalXp: p.totalXp + xp,
            coins: p.coins + def.rewardCoins,
            updatedAt: now,
          ),
        );
        await tx.putAchievement(
          AchievementRecord(
            achievementId: achievementId,
            claimed: true,
            claimedAt: now,
          ),
        );
        return ClaimSucceeded(coins: def.rewardCoins, xp: xp);
      });

  // -------------------------------------------------------------------------
  // Misc
  // -------------------------------------------------------------------------

  @override
  ContentInfo contentInfo() => ContentInfo(
    appName: config.appName,
    engineVersion: engineVersion,
    contentPackId: content.packId,
    contentVersion: content.contentVersion,
    schemaVersion: content.schemaVersion,
    review: content.review,
    policyStatus: _policy.status,
    issues: content.issues,
  );

  @override
  Future<void> resetProgress() => _store.resetAll();
}
