import '../models/content.dart';
import '../util/deterministic_random.dart';

/// Deterministic per (gameId, dateKey) question selection, offline.
class DailyChallengeGenerator {
  const DailyChallengeGenerator();

  static int seedFor(String gameId, String dateKey) =>
      fnv1a32('$gameId|$dateKey');

  /// Eligible: supported [ChoiceQuestion]s referenced by non-blocked levels,
  /// de-duplicated, in pack order.
  List<String> eligibleQuestionIds(ContentPack pack) {
    final seen = <String>{};
    final out = <String>[];
    for (final level in pack.levels) {
      if (pack.blockedLevels.containsKey(level.id)) continue;
      for (final qid in level.questionIds) {
        if (pack.questions[qid] is ChoiceQuestion && seen.add(qid)) {
          out.add(qid);
        }
      }
    }
    return out;
  }

  List<String> pick({
    required String gameId,
    required String dateKey,
    required ContentPack pack,
    required int count,
  }) {
    final shuffled = DeterministicRandom(
      seedFor(gameId, dateKey),
    ).shuffled(eligibleQuestionIds(pack));
    return shuffled.take(count).toList();
  }
}
