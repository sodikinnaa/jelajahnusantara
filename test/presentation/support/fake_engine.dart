import 'dart:async';

import 'package:eduquest/domain/config/game_config.dart';
import 'package:eduquest/domain/engine/engine_api.dart';
import 'package:eduquest/domain/models/content.dart';

/// Configurable in-memory [EduQuestEngine] for presentation widget tests.
/// It does NOT reproduce real reward math; it only returns plausible read
/// models and records calls so tests can assert UI behaviour.
class FakeEngine implements EduQuestEngine {
  FakeEngine({
    this.player = true,
    bool livesEnabled = true,
    bool streakEnabled = true,
    bool achievementEnabled = true,
    bool dailyEnabled = true,
    bool provisional = true,
    int lives = 5,
    this.secondsToNextLife,
    int? refillCostCoins = 50,
    this.coins = 1250,
    this.nickname = 'Bima',
  }) : config = buildConfig(
         livesEnabled: livesEnabled,
         streakEnabled: streakEnabled,
         achievementEnabled: achievementEnabled,
         dailyEnabled: dailyEnabled,
         provisional: provisional,
         refillCostCoins: refillCostCoins,
       ),
       livesCurrent = lives;

  // ------------------------------------------------------------------ state
  @override
  final GameConfig config;

  @override
  final ContentPack content = buildContent();

  bool player;
  String nickname;
  String avatarId = 'avatar_bima';
  int coins;
  int totalXp = 850;
  int livesCurrent;
  int? secondsToNextLife;
  bool clockRollback = false;

  final Map<String, LevelStatus> statuses = {
    'l1': LevelStatus.completed,
    'l2': LevelStatus.unlocked,
    'l3': LevelStatus.locked,
    'l4': LevelStatus.unlocked,
  };
  final Map<String, int> stars = {'l1': 3};
  final Map<String, LevelBlock> blocks = {
    'l4': const LevelBlock(
      code: 'unsupported_question_type',
      message: 'Tipe soal "matching" belum didukung.',
    ),
  };

  StreakView streak = const StreakView(
    enabled: true,
    current: 7,
    longest: 9,
    completedToday: false,
  );

  late List<AchievementView> achievements = [
    AchievementView(
      def: const AchievementDef(
        id: 'a1',
        title: 'Pejuang Pemula',
        description: 'Selesaikan 10 level',
        criteriaType: 'levels_completed',
        targetCount: 10,
        rewardCoins: 100,
      ),
      current: 10,
      state: AchievementState.claimable,
    ),
    AchievementView(
      def: const AchievementDef(
        id: 'a2',
        title: 'Ahli Sejarah',
        description: 'Jawab 100 soal dengan benar',
        criteriaType: 'correct_answers',
        targetCount: 100,
        rewardCoins: 200,
      ),
      current: 66,
      state: AchievementState.inProgress,
    ),
    AchievementView(
      def: const AchievementDef(
        id: 'a3',
        title: 'Penjelajah Nusantara',
        description: 'Selesaikan 5 chapter',
        criteriaType: 'chapters_completed',
        targetCount: 5,
        rewardCoins: 50,
      ),
      current: 5,
      state: AchievementState.claimed,
    ),
  ];

  bool dailyCompletedToday = false;
  int dailySecondsUntilReset = 15 * 3600 + 32 * 60 + 10;

  /// When set, [claimAchievement] waits for it (to test double taps).
  Completer<void>? claimGate;

  /// When set, [completeSession] returns this.
  SessionResult? resultOverride;

  /// When set, [loadHome] throws it.
  Object? homeError;

  final List<String> calls = [];
  int count(String method) => calls.where((c) => c == method).length;

  final Map<String, _FakeSession> _sessions = {};
  int _sessionSeq = 0;

  // ---------------------------------------------------------------- helpers
  LivesView get lives => LivesView(
    enabled: config.features.livesEnabled,
    current: livesCurrent,
    max: config.policy.lives.maxLives,
    secondsToNextLife: livesCurrent >= config.policy.lives.maxLives
        ? null
        : secondsToNextLife,
    refillCostCoins: config.policy.lives.refillCostCoins,
    canAffordRefill:
        config.policy.lives.refillCostCoins != null &&
        coins >= config.policy.lives.refillCostCoins!,
    clockRollbackDetected: clockRollback,
  );

  PlayerProfile get profile => PlayerProfile(
    nickname: nickname,
    avatarId: avatarId,
    totalXp: totalXp,
    coins: coins,
  );

  PlayerLevelInfo get playerLevel => PlayerLevelInfo(
    level: 12,
    totalXp: totalXp,
    currentLevelFloorXp: 0,
    nextLevelXp: 1200,
  );

  LevelNode node(Level level) {
    final idx = content.levels.indexOf(level);
    final prev = level.unlockRequirement == null
        ? null
        : content.levels.firstWhere((l) => l.id == level.unlockRequirement);
    return LevelNode(
      level: level,
      status: statuses[level.id] ?? LevelStatus.locked,
      stars: stars[level.id] ?? 0,
      block: blocks[level.id],
      requiredLevelTitle:
          prev?.title ?? (idx > 0 ? content.levels[idx - 1].title : null),
    );
  }

  Level _level(String id) => content.levels.firstWhere(
    (l) => l.id == id,
    orElse: () => throw StateError('Unknown level $id'),
  );

  ChapterView _chapterView(Chapter c) {
    final nodes = content.levels
        .where((l) => l.chapterId == c.id)
        .map(node)
        .toList();
    return ChapterView(
      chapter: c,
      levels: nodes,
      completedCount: nodes
          .where((n) => n.status == LevelStatus.completed)
          .length,
      isUnlocked: nodes.any((n) => n.status != LevelStatus.locked),
    );
  }

  /// Creates a session directly (bypassing checks) for quiz/result tests.
  String createSession(String levelId, {SessionKind kind = SessionKind.level}) {
    final level = _level(levelId);
    final id = 's${++_sessionSeq}';
    _sessions[id] = _FakeSession(
      id: id,
      kind: kind,
      levelId: kind == SessionKind.level ? levelId : null,
      title: kind == SessionKind.level ? level.title : 'Tantangan Harian',
      questions: level.questionIds
          .map((q) => content.questions[q])
          .whereType<ChoiceQuestion>()
          .toList(),
    );
    return id;
  }

  QuizSessionView _view(_FakeSession s) => QuizSessionView(
    sessionId: s.id,
    kind: s.kind,
    levelId: s.levelId,
    title: s.title,
    questions: s.questions,
    answered: Map.of(s.answered),
    lives: lives,
    dateKey: s.kind == SessionKind.dailyChallenge ? '2026-10-02' : null,
  );

  // ---------------------------------------------------------------- engine
  @override
  Future<bool> hasPlayer() async {
    calls.add('hasPlayer');
    return player;
  }

  @override
  Future<void> completeOnboarding({
    required String nickname,
    required String avatarId,
  }) async {
    calls.add('completeOnboarding');
    final n = _validate(nickname);
    this.nickname = n;
    this.avatarId = avatarId;
    player = true;
  }

  String _validate(String raw) {
    final n = raw.trim();
    if (n.isEmpty) return config.policy.onboarding.defaultNickname;
    if (n.length < 3 || n.length > 20) {
      throw const NicknameInvalid('Nama harus 3–20 karakter.');
    }
    return n;
  }

  @override
  Future<HomeSummary> loadHome() async {
    calls.add('loadHome');
    if (homeError != null) throw homeError!;
    final cont = content.levels
        .map(node)
        .where((n) => n.status == LevelStatus.unlocked)
        .firstOrNull;
    return HomeSummary(
      appName: config.appName,
      currencyName: config.currencyName,
      profile: profile,
      playerLevel: playerLevel,
      lives: lives,
      streak: StreakView(
        enabled: config.features.streakEnabled,
        current: streak.current,
        longest: streak.longest,
        completedToday: streak.completedToday,
      ),
      continueLevel: cont,
      allLevelsCompleted: cont == null,
      overallProgress: 0.25,
      dailyChallengeAvailable:
          config.features.dailyChallengeEnabled && !dailyCompletedToday,
      claimableAchievements: achievements
          .where((a) => a.state == AchievementState.claimable)
          .length,
      features: config.features,
      policyIsProvisional: config.policy.isProvisional,
    );
  }

  @override
  Future<List<ChapterView>> loadChapters() async {
    calls.add('loadChapters');
    return content.chapters.map(_chapterView).toList();
  }

  @override
  Future<ChapterView> loadChapter(String chapterId) async {
    calls.add('loadChapter');
    return _chapterView(content.chapters.firstWhere((c) => c.id == chapterId));
  }

  @override
  Future<LevelNode> loadLevel(String levelId) async => node(_level(levelId));

  @override
  Future<LessonView> loadLesson(String levelId) async {
    calls.add('loadLesson');
    final level = _level(levelId);
    return LessonView(
      level: level,
      chapter: content.chapters.firstWhere((c) => c.id == level.chapterId),
      lesson: content.lessons[level.lessonId]!,
      levelBlock: blocks[levelId],
      lives: lives,
    );
  }

  @override
  Future<StartQuizResult> startLevelQuiz(String levelId) async {
    calls.add('startLevelQuiz');
    final n = node(_level(levelId));
    if (n.status == LevelStatus.locked) {
      return QuizBlockedLocked(requiredLevelTitle: n.requiredLevelTitle);
    }
    if (n.block != null) return QuizBlockedContent(n.block!);
    if (config.features.livesEnabled && livesCurrent <= 0) {
      return QuizBlockedNoLives(lives);
    }
    final id = createSession(levelId);
    return QuizStarted(_view(_sessions[id]!));
  }

  @override
  Future<StartQuizResult> startDailyChallenge() async {
    calls.add('startDailyChallenge');
    if (!config.features.dailyChallengeEnabled) {
      return const QuizBlockedFeatureDisabled();
    }
    if (dailyCompletedToday) return const QuizBlockedDailyDone();
    final id = createSession('l1', kind: SessionKind.dailyChallenge);
    return QuizStarted(_view(_sessions[id]!));
  }

  @override
  Future<QuizSessionView?> loadSession(String sessionId) async {
    calls.add('loadSession');
    final s = _sessions[sessionId];
    return s == null ? null : _view(s);
  }

  @override
  Future<AnswerFeedback> submitAnswer({
    required String sessionId,
    required String questionId,
    required String optionId,
  }) async {
    calls.add('submitAnswer');
    final s = _sessions[sessionId]!;
    final existing = s.answered[questionId];
    if (existing != null) return existing;
    final q = s.questions.firstWhere((q) => q.id == questionId);
    final correct = q.correctOptionId == optionId;
    final consumes =
        config.features.livesEnabled && s.kind == SessionKind.level;
    final lost = (!correct && consumes) ? 1 : 0;
    livesCurrent -= lost;
    final out = consumes && lost == 1 && livesCurrent <= 0;
    final fb = AnswerFeedback(
      questionId: questionId,
      selectedOptionId: optionId,
      correctOptionId: q.correctOptionId,
      isCorrect: correct,
      explanation: q.explanation,
      xpPreview: correct ? config.policy.rewards.xpPerCorrectAnswer : 0,
      livesLost: lost,
      livesAfter: lives,
      outOfLives: out,
      isLastQuestion: s.questions.last.id == questionId,
    );
    s.answered[questionId] = fb;
    return fb;
  }

  @override
  Future<SessionResult> completeSession(String sessionId) async {
    calls.add('completeSession');
    if (resultOverride != null) return resultOverride!;
    final s = _sessions[sessionId];
    if (s == null) throw StateError('Unknown session $sessionId');
    final correct = s.answered.values.where((f) => f.isCorrect).length;
    final total = s.questions.length;
    final already = s.completed;
    s.completed = true;
    return SessionResult(
      sessionId: sessionId,
      kind: s.kind,
      levelId: s.levelId,
      title: s.title,
      correct: correct,
      total: total,
      stars: correct == total ? 3 : (correct * 3 ~/ total),
      passed: correct * 3 >= total * 2,
      isReplay: false,
      totalXp: correct * 10 + 20,
      totalCoins: 5,
      lines: [
        RewardLine(label: 'Jawaban benar', xp: correct * 10, coins: 0),
        const RewardLine(label: 'Level selesai', xp: 20, coins: 5),
      ],
      playerLevelBefore: playerLevel,
      playerLevelAfter: playerLevel,
      nextLevelId: 'l2',
      nextLevelUnlocked: true,
      newlyClaimableAchievements: const [],
      streak: streak,
      alreadyApplied: already,
    );
  }

  @override
  Future<void> abandonSession(String sessionId) async {
    calls.add('abandonSession');
  }

  @override
  Future<LivesView> loadLives() async => lives;

  @override
  Future<RefillResult> refillLivesWithCoins() async {
    calls.add('refillLivesWithCoins');
    final cost = config.policy.lives.refillCostCoins;
    if (cost == null || !config.features.livesEnabled) {
      return const RefillNotAvailable();
    }
    if (coins < cost) return const RefillInsufficientCoins();
    coins -= cost;
    livesCurrent = config.policy.lives.maxLives;
    return RefillSucceeded(lives);
  }

  @override
  Future<DailyChallengeStatus> loadDailyChallenge() async {
    calls.add('loadDailyChallenge');
    return DailyChallengeStatus(
      enabled: config.features.dailyChallengeEnabled,
      dateKey: '2026-10-02',
      questionCount: config.policy.dailyChallenge.questionCount,
      rewardXp: config.policy.dailyChallenge.rewardXp,
      rewardCoins: config.policy.dailyChallenge.rewardCoins,
      completedToday: dailyCompletedToday,
      secondsUntilReset: dailySecondsUntilReset,
    );
  }

  @override
  Future<List<AchievementView>> loadAchievements() async {
    calls.add('loadAchievements');
    return List.of(achievements);
  }

  @override
  Future<ClaimResult> claimAchievement(String achievementId) async {
    calls.add('claimAchievement');
    if (claimGate != null) await claimGate!.future;
    final i = achievements.indexWhere((a) => a.def.id == achievementId);
    final a = achievements[i];
    if (a.state == AchievementState.claimed) return const ClaimAlreadyClaimed();
    if (a.state != AchievementState.claimable) return const ClaimNotEligible();
    achievements[i] = AchievementView(
      def: a.def,
      current: a.current,
      state: AchievementState.claimed,
    );
    coins += a.def.rewardCoins;
    return ClaimSucceeded(coins: a.def.rewardCoins, xp: a.def.rewardXp);
  }

  @override
  Future<ProfileSummary> loadProfile() async {
    calls.add('loadProfile');
    return ProfileSummary(
      profile: profile,
      playerLevel: playerLevel,
      levelsCompleted: statuses.values
          .where((s) => s == LevelStatus.completed)
          .length,
      totalLevels: content.levels.length,
      totalStars: stars.values.fold(0, (a, b) => a + b),
      longestStreak: streak.longest,
      currentStreak: streak.current,
      availableAvatarIds: config.policy.onboarding.avatarIds,
    );
  }

  @override
  Future<void> updateProfile({
    required String nickname,
    required String avatarId,
  }) async {
    calls.add('updateProfile');
    this.nickname = _validate(nickname);
    this.avatarId = avatarId;
  }

  @override
  ContentInfo contentInfo() => ContentInfo(
    appName: config.appName,
    engineVersion: '1.0.0',
    contentPackId: config.contentPackId,
    contentVersion: config.contentVersion,
    schemaVersion: config.schemaVersion,
    review: content.review,
    policyStatus: config.policy.status,
    issues: content.issues,
  );

  @override
  Future<void> resetProgress() async {
    calls.add('resetProgress');
    player = false;
  }
}

class _FakeSession {
  _FakeSession({
    required this.id,
    required this.kind,
    required this.levelId,
    required this.title,
    required this.questions,
  });
  final String id;
  final SessionKind kind;
  final String? levelId;
  final String title;
  final List<ChoiceQuestion> questions;
  final Map<String, AnswerFeedback> answered = {};
  bool completed = false;
}

// -------------------------------------------------------------------------
// Fixtures
// -------------------------------------------------------------------------

GameConfig buildConfig({
  bool livesEnabled = true,
  bool streakEnabled = true,
  bool achievementEnabled = true,
  bool dailyEnabled = true,
  bool provisional = true,
  int? refillCostCoins = 50,
}) => GameConfig(
  gameId: 'jelajah_nusantara',
  appName: 'Jelajah Nusantara',
  tagline: 'Kuis Sejarah Indonesia',
  contentPackId: 'history_id',
  brandPackId: 'history',
  contentVersion: 1,
  schemaVersion: '1.0',
  currencyName: 'Koin',
  features: FeatureFlags(
    xpEnabled: true,
    livesEnabled: livesEnabled,
    streakEnabled: streakEnabled,
    achievementEnabled: achievementEnabled,
    dailyChallengeEnabled: dailyEnabled,
    adsEnabled: false,
  ),
  policy: GameplayPolicy(
    status: provisional ? 'provisional_demo' : 'approved',
    pass: const PassPolicy(minRatio: Fraction(2, 3)),
    stars: const StarPolicy(
      threeStars: Fraction(1, 1),
      twoStars: Fraction(2, 3),
      oneStar: Fraction(1, 3),
    ),
    rewards: const RewardPolicy(
      xpPerCorrectAnswer: 10,
      levelCompleteXp: 20,
      perfectBonusXp: 10,
      perfectBonusCoins: 5,
      replayXpPercent: 50,
      replayCoinPercent: 0,
      awardCorrectAnswerXpOnFail: true,
    ),
    lives: LivesPolicy(
      maxLives: 5,
      regenerationSeconds: 1800,
      refillCostCoins: refillCostCoins,
      outOfLivesBehavior: OutOfLivesBehavior.endSession,
      startingLives: 5,
    ),
    progression: const ProgressionPolicy(levelXpThresholds: [0, 100, 250]),
    streak: const StreakPolicy(milestones: []),
    dailyChallenge: const DailyChallengePolicy(
      questionCount: 10,
      rewardXp: 100,
      rewardCoins: 50,
      consumesLives: false,
    ),
    quiz: const QuizPolicy(
      shuffleOptions: false,
      hintEnabled: false,
      skipEnabled: false,
    ),
    onboarding: const OnboardingPolicy(
      startingCoins: 100,
      defaultNickname: 'Petualang',
      avatarIds: ['avatar_bima', 'avatar_srikandi', 'avatar_garuda'],
    ),
    calendar: CalendarPolicy.deviceLocalDate,
  ),
);

const _review = ReviewInfo(status: 'needs_human_review');

ContentPack buildContent() {
  const chapters = [
    Chapter(
      id: 'ch1',
      order: 1,
      title: 'Kerajaan Nusantara',
      description: 'Jejak kerajaan-kerajaan besar di Nusantara.',
    ),
    Chapter(
      id: 'ch2',
      order: 2,
      title: 'Masa Kolonial dan Perlawanan Rakyat',
      description: 'Perlawanan terhadap penjajahan.',
    ),
  ];
  const levels = [
    Level(
      id: 'l1',
      chapterId: 'ch1',
      order: 1,
      title: 'Candi Borobudur',
      description: 'Warisan dunia dari Nusantara.',
      lessonId: 'les1',
      questionIds: ['q1', 'q2', 'q3'],
    ),
    Level(
      id: 'l2',
      chapterId: 'ch1',
      order: 2,
      title: 'Kerajaan Majapahit',
      description: 'Kerajaan besar di Jawa Timur.',
      lessonId: 'les2',
      questionIds: ['q1', 'q2'],
      unlockRequirement: 'l1',
    ),
    Level(
      id: 'l3',
      chapterId: 'ch1',
      order: 3,
      title: 'Kerajaan Sriwijaya',
      description: 'Kerajaan maritim.',
      lessonId: 'les3',
      questionIds: ['q1'],
      unlockRequirement: 'l2',
    ),
    Level(
      id: 'l4',
      chapterId: 'ch2',
      order: 1,
      title: 'Perang Diponegoro',
      description: 'Perlawanan Pangeran Diponegoro.',
      lessonId: 'les4',
      questionIds: ['qx'],
      unlockRequirement: 'l3',
    ),
  ];
  const longParagraph =
      'Candi Borobudur adalah candi Buddha terbesar di dunia yang dibangun '
      'pada abad ke-8 oleh Dinasti Syailendra. Candi ini berada di Magelang, '
      'Jawa Tengah dan telah diakui sebagai Warisan Dunia oleh UNESCO.';
  Lesson lesson(String id, String title) => Lesson(
    id: id,
    title: title,
    subtitle: 'Warisan Dunia dari Nusantara',
    paragraphs: const [longParagraph, longParagraph, longParagraph],
    image: 'assets/does/not/exist.png',
    funFact:
        'Candi Borobudur terdiri dari lebih dari 2.600 panel relief yang '
        'menggambarkan ajaran Buddha.',
    highlights: const ['Abad ke-8', 'Dinasti Syailendra', 'UNESCO'],
    review: _review,
  );
  return ContentPack(
    packId: 'history_id',
    contentVersion: 1,
    schemaVersion: '1.0',
    chapters: chapters,
    levels: levels,
    lessons: {
      'les1': lesson('les1', 'Candi Borobudur'),
      'les2': lesson('les2', 'Kerajaan Majapahit'),
      'les3': lesson('les3', 'Kerajaan Sriwijaya'),
      'les4': lesson('les4', 'Perang Diponegoro'),
    },
    questions: const {
      'q1': ChoiceQuestion(
        id: 'q1',
        type: 'multiple_choice',
        review: _review,
        prompt: 'Di provinsi manakah Candi Borobudur berada?',
        options: [
          AnswerOption(id: 'a', text: 'Jawa Barat'),
          AnswerOption(id: 'b', text: 'Jawa Tengah'),
          AnswerOption(id: 'c', text: 'Jawa Timur'),
          AnswerOption(id: 'd', text: 'Yogyakarta'),
        ],
        correctOptionId: 'b',
        explanation:
            'Candi Borobudur berada di Provinsi Jawa Tengah dan merupakan '
            'warisan budaya dunia yang diakui UNESCO pada tahun 1991.',
      ),
      'q2': ChoiceQuestion(
        id: 'q2',
        type: 'true_false',
        review: _review,
        prompt: 'Candi Borobudur adalah candi Buddha.',
        options: [
          AnswerOption(id: 't', text: 'Benar'),
          AnswerOption(id: 'f', text: 'Salah'),
        ],
        correctOptionId: 't',
        explanation: 'Borobudur adalah candi Buddha.',
      ),
      'q3': ChoiceQuestion(
        id: 'q3',
        type: 'multiple_choice',
        review: _review,
        prompt:
            'Dinasti manakah yang membangun Candi Borobudur pada abad ke-8 '
            'menurut catatan sejarah yang paling banyak diterima?',
        options: [
          AnswerOption(
            id: 'x1',
            text:
                'Dinasti Syailendra yang berkuasa di Jawa Tengah bagian '
                'selatan pada masa Kerajaan Medang',
          ),
          AnswerOption(id: 'x2', text: 'Dinasti Sanjaya'),
          AnswerOption(id: 'x3', text: 'Dinasti Rajasa'),
          AnswerOption(id: 'x4', text: 'Dinasti Isyana'),
        ],
        correctOptionId: 'x1',
        explanation: 'Dibangun oleh Dinasti Syailendra.',
      ),
      'qx': UnsupportedQuestion(
        id: 'qx',
        type: 'matching',
        review: _review,
        reason: 'unsupported',
      ),
    },
    achievements: const [],
    issues: const [],
    blockedLevels: const {},
    review: _review,
  );
}

SessionResult buildResult({
  String sessionId = 's1',
  SessionKind kind = SessionKind.level,
  int correct = 3,
  int total = 3,
  int stars = 3,
  bool passed = true,
  int xp = 50,
  int coins = 25,
  int levelBefore = 2,
  int levelAfter = 3,
  bool alreadyApplied = false,
  List<AchievementView> newlyClaimable = const [],
  String? nextLevelId = 'l2',
  bool nextLevelUnlocked = true,
}) => SessionResult(
  sessionId: sessionId,
  kind: kind,
  levelId: kind == SessionKind.level ? 'l1' : null,
  title: kind == SessionKind.level ? 'Candi Borobudur' : 'Tantangan Harian',
  correct: correct,
  total: total,
  stars: stars,
  passed: passed,
  isReplay: false,
  totalXp: xp,
  totalCoins: coins,
  lines: [
    RewardLine(label: 'Jawaban benar', xp: xp - 20, coins: 0),
    RewardLine(label: 'Level selesai', xp: 20, coins: coins),
  ],
  playerLevelBefore: PlayerLevelInfo(
    level: levelBefore,
    totalXp: 240,
    currentLevelFloorXp: 100,
    nextLevelXp: 250,
  ),
  playerLevelAfter: PlayerLevelInfo(
    level: levelAfter,
    totalXp: 290,
    currentLevelFloorXp: 250,
    nextLevelXp: 450,
  ),
  nextLevelId: nextLevelId,
  nextLevelUnlocked: nextLevelUnlocked,
  newlyClaimableAchievements: newlyClaimable,
  streak: const StreakView(
    enabled: true,
    current: 3,
    longest: 3,
    completedToday: true,
  ),
  alreadyApplied: alreadyApplied,
);
