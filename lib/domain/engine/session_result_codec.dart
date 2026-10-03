// Pure Dart JSON codec for persisting a completed SessionResult so that an
// idempotent retry (even after restart) returns the same result.
import 'dart:convert';

import '../models/content.dart';
import 'engine_api.dart';

abstract final class SessionResultCodec {
  static Map<String, Object?> _level(PlayerLevelInfo l) => {
    'level': l.level,
    'totalXp': l.totalXp,
    'floor': l.currentLevelFloorXp,
    'next': l.nextLevelXp,
  };

  static PlayerLevelInfo _levelFrom(Map<String, dynamic> m) => PlayerLevelInfo(
    level: m['level'] as int,
    totalXp: m['totalXp'] as int,
    currentLevelFloorXp: m['floor'] as int,
    nextLevelXp: m['next'] as int,
  );

  static String encode(SessionResult r) => jsonEncode({
    'sessionId': r.sessionId,
    'kind': r.kind.name,
    'levelId': r.levelId,
    'title': r.title,
    'correct': r.correct,
    'total': r.total,
    'stars': r.stars,
    'passed': r.passed,
    'isReplay': r.isReplay,
    'totalXp': r.totalXp,
    'totalCoins': r.totalCoins,
    'lines': [
      for (final l in r.lines) {'label': l.label, 'xp': l.xp, 'coins': l.coins},
    ],
    'before': _level(r.playerLevelBefore),
    'after': _level(r.playerLevelAfter),
    'nextLevelId': r.nextLevelId,
    'nextLevelUnlocked': r.nextLevelUnlocked,
    'achievements': [
      for (final a in r.newlyClaimableAchievements)
        {'id': a.def.id, 'current': a.current, 'state': a.state.name},
    ],
    'streak': {
      'enabled': r.streak.enabled,
      'current': r.streak.current,
      'longest': r.streak.longest,
      'completedToday': r.streak.completedToday,
    },
  });

  /// Achievement defs no longer present in [achievements] are skipped.
  static SessionResult decode(
    String json, {
    required List<AchievementDef> achievements,
    required bool alreadyApplied,
  }) {
    final m = jsonDecode(json) as Map<String, dynamic>;
    final defs = {for (final d in achievements) d.id: d};
    final streak = m['streak'] as Map<String, dynamic>;
    return SessionResult(
      sessionId: m['sessionId'] as String,
      kind: SessionKind.values.byName(m['kind'] as String),
      levelId: m['levelId'] as String?,
      title: m['title'] as String,
      correct: m['correct'] as int,
      total: m['total'] as int,
      stars: m['stars'] as int,
      passed: m['passed'] as bool,
      isReplay: m['isReplay'] as bool,
      totalXp: m['totalXp'] as int,
      totalCoins: m['totalCoins'] as int,
      lines: [
        for (final l in (m['lines'] as List).cast<Map<String, dynamic>>())
          RewardLine(
            label: l['label'] as String,
            xp: l['xp'] as int,
            coins: l['coins'] as int,
          ),
      ],
      playerLevelBefore: _levelFrom(m['before'] as Map<String, dynamic>),
      playerLevelAfter: _levelFrom(m['after'] as Map<String, dynamic>),
      nextLevelId: m['nextLevelId'] as String?,
      nextLevelUnlocked: m['nextLevelUnlocked'] as bool,
      newlyClaimableAchievements: [
        for (final a
            in (m['achievements'] as List).cast<Map<String, dynamic>>())
          if (defs[a['id']] case final def?)
            AchievementView(
              def: def,
              current: a['current'] as int,
              state: AchievementState.values.byName(a['state'] as String),
            ),
      ],
      streak: StreakView(
        enabled: streak['enabled'] as bool,
        current: streak['current'] as int,
        longest: streak['longest'] as int,
        completedToday: streak['completedToday'] as bool,
      ),
      alreadyApplied: alreadyApplied,
    );
  }
}
