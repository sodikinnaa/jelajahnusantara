import '../config/game_config.dart';
import '../engine/engine_api.dart';
import '../models/content.dart';
import '../quiz/scoring.dart';

/// Reward line labels (display text, Indonesian per product language).
abstract final class RewardLabels {
  static const correctAnswers = 'Jawaban benar';
  static const levelComplete = 'Level selesai';
  static const perfectBonus = 'Bonus sempurna';
  static const dailyChallenge = 'Tantangan harian';
  static String streak(int days) => 'Streak $days hari';
}

class RewardBreakdown {
  const RewardBreakdown(this.lines);
  final List<RewardLine> lines;
  int get totalXp => lines.fold(0, (s, l) => s + l.xp);
  int get totalCoins => lines.fold(0, (s, l) => s + l.coins);
}

class RewardCalculator {
  const RewardCalculator(this.policy);
  final RewardPolicy policy;

  /// Pass: per-correct XP + completion (level.xpReward overrides policy) +
  /// level coins + perfect bonus. Fail: per-correct XP only when
  /// [RewardPolicy.awardCorrectAnswerXpOnFail], never coins.
  /// Replay: each line is scaled by the replay percentages (integer floor).
  RewardBreakdown levelReward({
    required Level level,
    required QuizScore score,
    required bool isReplay,
  }) {
    final lines = <RewardLine>[];
    final correctXp = score.correct * policy.xpPerCorrectAnswer;
    if (score.passed) {
      lines.add(
        RewardLine(label: RewardLabels.correctAnswers, xp: correctXp, coins: 0),
      );
      lines.add(
        RewardLine(
          label: RewardLabels.levelComplete,
          xp: level.xpReward ?? policy.levelCompleteXp,
          coins: level.coinReward,
        ),
      );
      if (score.perfect) {
        lines.add(
          RewardLine(
            label: RewardLabels.perfectBonus,
            xp: policy.perfectBonusXp,
            coins: policy.perfectBonusCoins,
          ),
        );
      }
    } else if (policy.awardCorrectAnswerXpOnFail) {
      lines.add(
        RewardLine(label: RewardLabels.correctAnswers, xp: correctXp, coins: 0),
      );
    }
    final scaled = isReplay
        ? [
            for (final l in lines)
              RewardLine(
                label: l.label,
                xp: l.xp * policy.replayXpPercent ~/ 100,
                coins: l.coins * policy.replayCoinPercent ~/ 100,
              ),
          ]
        : lines;
    return RewardBreakdown(
      scaled.where((l) => l.xp != 0 || l.coins != 0).toList(),
    );
  }
}
